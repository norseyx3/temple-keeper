"""Commands for teams, duels between players and trials against guardians."""
from __future__ import annotations

import random

import discord
from discord import app_commands
from discord.ext import commands

from . import render
from .boss import OLD_ENEMY, REST, STRIKE_WAIT
from .cards import PANTHEONS
from .collecting import my_card, pick_copy
from .contest import BOONS, TEAM_WEIGHT, Climb, Contest, Fighter, Round, choose, weight
from .game import Game, GameError
from .ui import GEMS, STAT_ICON, Button, View, copy_line, embed, paint, stats_line


def team_text(team: list[Fighter], used=()) -> str:
    out = []
    for i, f in enumerate(team):
        name = f"{f.card.name}{' ' + '★' * f.stars if f.stars else ''}"
        line = f"{GEMS[f.card.rarity]} **{name}** {stats_line(f)}\n-# {BOONS[f.card.pantheon][0]}: {BOONS[f.card.pantheon][1]}"
        out.append(f"~~{name}~~" if i in used else line)
    return "\n".join(out)


def round_text(r: Round, n: int, names: tuple[str, str]) -> str:
    won = "tie" if r.winner is None else f"**{names[r.winner]}** wins"
    boons = [f"{BOONS[r.cards[s].card.pantheon][0]}" for s in (0, 1) if r.boons[s]]
    side = [f"{r.cards[s].card.name} **{r.totals[s]}**" for s in (0, 1)]
    return f"{STAT_ICON[r.stat]} Round {n}: {side[0]} against {side[1]}, {won}" + (f" ({', '.join(boons)})" if boons else "")


def team_picture(a: list[Fighter], b: list[Fighter]):
    return render.row([render.card_image(f.card, None, "plain", f.stars) for f in a + b], 300, gap=10, per_row=3)


class ContestView(View):
    """One contest on one message. Side 1 may be the computer."""
    def __init__(self, contest: Contest, players: tuple[int, int | None], names: tuple[str, str], rng, finish, title: str):
        super().__init__(timeout=200, only={p for p in players if p is not None})
        self.contest, self.players, self.names, self.rng, self.finish, self.title = contest, players, names, rng, finish, title
        self.result: str | None = None
        self.build()

    def build(self):
        self.clear_items()
        if self.result:
            return
        if self.players[1] is None:
            for i in self.contest.left(0):
                f = self.contest.teams[0][i]
                self.add_item(Button(f"{f.card.name} ({f.stat(self.contest.stat)})"[:80], self.player(i), discord.ButtonStyle.primary))
        else:
            self.add_item(Button("Choose your card", self.open_hand, discord.ButtonStyle.primary))

    def embed(self) -> discord.Embed:
        c = self.contest
        e = embed(self.title)
        done = "\n".join(round_text(r, i, self.names) for i, r in enumerate(c.rounds, 1))
        if self.result:
            e.description = f"{done}\n\n{self.result}"
        else:
            now = f"**Round {c.number + 1} is a contest of {STAT_ICON[c.stat]} {c.stat.title()}.** Highest number wins."
            if c.foreseen and c.number < len(c.stats) - 1:
                now += "\nStill to come: " + ", ".join(f"{STAT_ICON[x]} {x.title()}" for x in c.stats[c.number + 1:])
            if self.players[1] is not None:
                ready = [self.names[s] for s in (0, 1) if c.picks[s] is not None]
                now += f"\n{ready[0]} has chosen." if ready else "\nBoth players choose in secret."
            e.description = f"{done}\n\n{now}" if done else now
        for s in (0, 1):
            e.add_field(name=f"{self.names[s]}: {c.score[s]}", value=team_text(c.teams[s], c.used[s]), inline=False)
        e.set_image(url="attachment://teams.webp")
        return e

    async def end(self) -> None:
        self.result = self.finish(self.contest.winner)
        self.build()
        self.stop()

    def player(self, i: int):
        async def play(interaction: discord.Interaction):
            if i in self.contest.used[0] or self.contest.over:
                raise GameError("That card has already been played.")
            self.contest.pick(1, choose(self.contest, 1, self.rng))
            self.contest.pick(0, i)
            if self.contest.over:
                await self.end()
            else:
                self.build()
            await interaction.response.edit_message(embed=self.embed(), view=self)
        return play

    async def open_hand(self, interaction: discord.Interaction):
        side = self.players.index(interaction.user.id)
        c, number = self.contest, self.contest.number
        if c.picks[side] is not None:
            raise GameError("You have chosen. Now it is up to your opponent.")
        hand = View(timeout=120)
        for i in c.left(side):
            f = c.teams[side][i]
            hand.add_item(Button(f"{f.card.name} ({f.stat(c.stat)})"[:80], self.secret(side, i, number), discord.ButtonStyle.primary))
        await interaction.response.send_message(f"Round {number + 1}: {STAT_ICON[c.stat]} {c.stat.title()}. Only you can see this.", view=hand, ephemeral=True)

    def secret(self, side: int, i: int, number: int):
        async def play(interaction: discord.Interaction):
            c = self.contest
            if self.result or c.number != number or c.picks[side] is not None:
                raise GameError("You have already chosen for that round.")
            c.pick(side, i)
            self.timeout = self.timeout  # a choice was made, so start the wait again
            if c.over:
                await self.end()
            else:
                self.build()
            await interaction.response.edit_message(content=f"You chose {c.teams[side][i].card.name}.", view=None)
            await self.message.edit(embed=self.embed(), view=self)
        return play

    async def on_timeout(self):
        if self.result:
            return
        c = self.contest
        # Whoever kept the other waiting loses; if neither chose, it is a draw.
        waiting = [s for s in (0, 1) if self.players[s] is not None and c.picks[s] is None]
        if self.players[1] is None:
            self.result = "Time ran out. " + self.finish(1)
        elif len(waiting) == 1:
            self.result = f"{self.names[waiting[0]]} took too long. " + self.finish(1 - waiting[0])
        else:
            self.result = "Nobody chose in time, so the duel is called off."
        self.build()
        if self.message:
            try:
                await self.message.edit(embed=self.embed(), view=self)
            except discord.HTTPException:
                pass


class ClimbView(ContestView):
    """A contest on the trials. Winning brings a choice of gifts and the next step."""
    def __init__(self, cog: "Dueling", climb: Climb, contest: Contest, user: discord.abc.User, foe: str, finish):
        self.cog, self.climb, self.user = cog, climb, user
        super().__init__(contest, (user.id, None), (user.display_name, foe), cog.rng, finish, f"Trial, step {climb.step}")

    def embed(self) -> discord.Embed:
        e = super().embed()
        if self.climb.taken:
            e.set_footer(text="Gifts: " + ", ".join(g.name for g in self.climb.taken[-12:]))
        return e

    async def end(self):
        self.result = self.finish(self.contest.winner)
        self.clear_items()
        if self.contest.winner != 0:
            self.stop()
            return
        gifts = self.climb.offers(self.rng)
        self.result += "\n\n" + "\n".join(f"**{g.name}**: {g.text}" for g in gifts)
        for g in gifts:
            self.add_item(Button(g.name, self.taker(g), discord.ButtonStyle.success))
        self.add_item(Button("Stop here", self.leave))

    def taker(self, gift):
        async def take(interaction: discord.Interaction):
            if self.is_finished():
                raise GameError("You have already chosen.")
            self.stop()
            self.climb.take(gift)
            await interaction.response.defer()
            view, file = await self.cog.trial_step(self.climb, self.user)
            view.message = interaction.message
            await interaction.edit_original_response(embed=view.embed(), attachments=[file], view=view)
        return take

    async def leave(self, interaction: discord.Interaction):
        self.stop()
        self.clear_items()
        await interaction.response.edit_message(embed=self.embed(), view=self)

    async def on_timeout(self):
        if not self.result:
            await super().on_timeout()
        elif self.message:
            self.clear_items()
            try:
                await self.message.edit(view=self)
            except discord.HTTPException:
                pass


class Challenge(View):
    def __init__(self, cog: "Dueling", a: discord.abc.User, b: discord.abc.User):
        super().__init__(timeout=300, only={a.id, b.id})
        self.cog, self.a, self.b = cog, a, b
        self.add_item(Button("Accept", self.accept, discord.ButtonStyle.success))
        self.add_item(Button("Decline", self.decline, discord.ButtonStyle.danger))

    async def decline(self, interaction: discord.Interaction):
        self.freeze()
        await interaction.response.edit_message(content=f"{interaction.user.display_name} called off the duel.", view=None)

    async def accept(self, interaction: discord.Interaction):
        if interaction.user.id != self.b.id:
            raise GameError(f"Only {self.b.display_name} can accept.")
        teams = [self.cog.fighters(self.a.id, self.a.display_name), self.cog.fighters(self.b.id)]
        self.stop()
        await interaction.response.defer()
        names = (self.a.display_name, self.b.display_name)
        ids = (self.a.id, self.b.id)

        def finish(winner):
            if winner is None:
                return "**It is a draw.**"
            self.cog.game.end_duel(ids[winner], ids[1 - winner])
            return f"**{names[winner]} wins the duel!**"
        view = ContestView(Contest.start(*teams, self.cog.rng), ids, names, self.cog.rng, finish, f"{names[0]} against {names[1]}")
        file = await paint(lambda: team_picture(*teams), "teams.webp")
        view.message = await interaction.edit_original_response(content=None, embed=view.embed(), attachments=[file], view=view)


class BossView(View):
    def __init__(self, cog: "Dueling", server: int):
        super().__init__(timeout=600)
        self.cog, self.server = cog, server
        self.add_item(Button("Strike with my team", self.strike, discord.ButtonStyle.danger))

    async def strike(self, interaction: discord.Interaction):
        game = self.cog.game
        game.visit(interaction.user.id, self.server)
        hit = game.strike(interaction.user.id, self.server)
        boss = game.bosses[game.boss(self.server)["boss"]]
        await interaction.response.defer()
        extra = f" {hit.old_enemies} old enem{'y' if hit.old_enemies == 1 else 'ies'} of the beast fought harder." if hit.old_enemies else ""
        text = f"{interaction.user.mention} strikes {boss.name} for **{hit.damage}**.{extra}"
        if hit.fell:
            self.stop()
            paid = "\n".join(f"<@{u}> earns {n} obols and a free pack" for u, n in list(hit.rewards.items())[:20])
            await interaction.followup.send(embed=embed(f"{boss.name} has fallen!", f"{text}\n\n{paid}", 0x7FF0DC))
        else:
            await interaction.followup.send(text, allowed_mentions=discord.AllowedMentions.none())
        e, file = await self.cog.boss_post(self.server)
        await interaction.edit_original_response(embed=e, attachments=[file], view=None if hit.fell else self)


class Dueling(commands.Cog):
    def __init__(self, bot):
        self.bot = bot
        self.game: Game = bot.game
        self.rng = random.SystemRandom()

    def fighters(self, uid: int, name: str | None = None) -> list[Fighter]:
        team = self.game.team(uid)
        if len(team) < 3:
            raise GameError(f"{name} needs a full team first." if name else "Choose three cards with /team first.")
        return [Fighter.of(c) for c in team]

    @app_commands.command(description=f"Choose your three cards for duels and trials, up to {TEAM_WEIGHT} weight")
    async def team(self, interaction: discord.Interaction, first: str | None = None, second: str | None = None, third: str | None = None):
        uid = interaction.user.id
        chosen = [t for t in (first, second, third) if t]
        if chosen and len(chosen) < 3:
            raise GameError("Name three cards, or none to see your team.")
        team = self.game.set_team(uid, [pick_copy(self.game, uid, t).id for t in chosen]) if chosen else self.game.team(uid)
        if not team:
            raise GameError("You have no team yet. Use /team and name three of your cards. "
                            f"Together they may weigh {TEAM_WEIGHT}: Mortal 1, Blessed 2, Heroic 3, Divine 4, Primordial 5.")
        await interaction.response.defer()
        file = await paint(lambda: render.row([render.card_image(c.card, c.serial, c.finish, c.stars) for c in team], 400), "team.webp")
        text = "\n".join(f"{copy_line(c)}\n-# {BOONS[c.card.pantheon][0]}: {BOONS[c.card.pantheon][1]}" for c in team)
        e = embed(f"{interaction.user.display_name}'s team", text)
        e.set_footer(text=f"Weight {weight(team)} of {TEAM_WEIGHT}")
        e.set_image(url="attachment://team.webp")
        await interaction.followup.send(embed=e, file=file)

    @team.autocomplete("first")
    @team.autocomplete("second")
    @team.autocomplete("third")
    async def _mine(self, interaction, typed: str):
        return await my_card(interaction, typed)

    @app_commands.command(description="Challenge someone to a duel of three rounds")
    async def duel(self, interaction: discord.Interaction, member: discord.User):
        if member.bot or member.id == interaction.user.id:
            raise GameError("Challenge another person. For a fight on your own, try /trial.")
        self.fighters(interaction.user.id)
        view = Challenge(self, interaction.user, member)
        await interaction.response.send_message(f"{member.mention}, {interaction.user.mention} challenges you to a duel! "
                                                "You need a /team to accept.", view=view)
        view.message = await interaction.original_response()

    async def boss_post(self, server: int) -> tuple[discord.Embed, discord.File]:
        state = self.game.boss(server)
        b = self.game.bosses[state["boss"]]
        file = await paint(lambda: render.boss_image(b.id, b.name, b.title, b.lore, b.weak, state["hp"], state["max_hp"]), "boss.webp")
        if state["fell_at"] is None:
            text = (f"Everyone here can strike with their /team every {STRIKE_WAIT // 3600} hours. {b.weak.title()} counts three times, "
                    f"and each {PANTHEONS[b.pantheon]} card adds {OLD_ENEMY}. All who struck are paid when it falls.")
        else:
            text = f"{b.name} has fallen. The next one comes <t:{int(state['fell_at'] + REST)}:R>."
        e = embed(None, text, 0xD64848)
        rows = self.game.strikers(server)[:10]
        if rows:
            e.add_field(name="Damage", value="\n".join(f"<@{u}> {n}" for u, n in rows))
        e.set_image(url="attachment://boss.webp")
        return e, file

    @app_commands.command(description="See the monster threatening this server, and strike it together")
    @app_commands.guild_only()
    async def boss(self, interaction: discord.Interaction):
        await interaction.response.defer()
        e, file = await self.boss_post(interaction.guild_id)
        standing = self.game.boss(interaction.guild_id)["fell_at"] is None
        view = BossView(self, interaction.guild_id) if standing else discord.utils.MISSING
        message = await interaction.followup.send(embed=e, file=file, view=view, wait=True)
        if standing:
            view.message = message

    @app_commands.command(description="Climb the trials. A climb goes on until you lose or stop, three climbs a day")
    async def trial(self, interaction: discord.Interaction):
        uid = interaction.user.id
        climb = Climb(self.fighters(uid), self.game.begin_trial(uid))
        await interaction.response.defer()
        view, file = await self.trial_step(climb, interaction.user)
        view.message = await interaction.followup.send(embed=view.embed(), file=file, view=view, wait=True)

    async def trial_step(self, climb: Climb, user: discord.abc.User) -> tuple[ContestView, discord.File]:
        name, contest = climb.next_contest(self.game.cards, self.rng)
        the = name if name.startswith("Champion") else f"The {name}"

        def finish(winner):
            earned = self.game.end_trial(user.id, climb.step, winner == 0)
            if winner == 0:
                return f"**You pass step {climb.step}** and earn {earned} obols. Take a gift and climb on, or stop here."
            return f"**{the} holds the way.** The climb ends on step {climb.step}. You earn {earned} obols for trying."
        view = ClimbView(self, climb, contest, user, the, finish)
        return view, await paint(lambda: team_picture(*contest.teams), "teams.webp")
