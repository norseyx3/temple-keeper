"""Commands for getting, looking at and swapping cards."""
from __future__ import annotations

import discord
from discord import app_commands
from discord.ext import commands

from . import render
from .cards import FINISHES, PANTHEONS, RARITIES
from .game import DAY, DRAW_OPEN, FESTIVAL_WEIGHT, PACK_PRICE, PANTHEON_PACK_PRICE, SET_REWARD, STAR_COST, Copy, Draw, Game, GameError
from .feats import FEATS
from .quests import ALL_DONE_REWARD, QUEST_REWARD
from .ui import (COLOURS, FOIL, GEMS, Button, Pages, View, card_line, copy_line, embed, paint, share_news, stats_line)

PER_PAGE = 12
PantheonChoice = [app_commands.Choice(name=v, value=k) for k, v in PANTHEONS.items()]
RarityChoice = [app_commands.Choice(name=r.title(), value=r) for r in RARITIES]


async def any_card(interaction: discord.Interaction, typed: str):
    game: Game = interaction.client.game
    return [app_commands.Choice(name=f"{c.name} ({c.pantheon_name}, {c.rarity.title()})"[:100], value=c.id)
            for c in game.cards.search(typed)]


async def my_card(interaction: discord.Interaction, typed: str):
    from .cards import fold
    game: Game = interaction.client.game
    out = []
    for c in game.collection(interaction.user.id):
        if fold(typed) in fold(c.label):
            out.append(app_commands.Choice(name=f"{c.label}{' (locked)' if c.locked else ''}"[:100], value=str(c.id)))
        if len(out) == 25:
            break
    return out


def pick_copy(game: Game, uid: int, typed: str, whose: str = "You don't") -> Copy:
    """The copy chosen from the list, or the best match for a typed name."""
    if typed.isdigit():
        return game.own(uid, int(typed))
    from .cards import fold
    hits = [c for c in game.collection(uid) if fold(typed) in fold(c.label)]
    if not hits:
        raise GameError(f"{whose} own a card called “{typed}”. Pick one from the list as you type.")
    return hits[0]


class DrawView(View):
    def __init__(self, game: Game, draw: Draw):
        super().__init__(timeout=DRAW_OPEN)
        self.game, self.draw = game, draw
        for i, pull in enumerate(draw.pulls):
            self.add_item(Button(pull.card.name[:80], self.taker(i), discord.ButtonStyle.primary, emoji=GEMS[pull.card.rarity]))

    def taker(self, i: int):
        async def take(interaction: discord.Interaction):
            copy = self.game.claim(self.draw, i, interaction.user.id)
            button = self.children[i]
            button.disabled, button.style = True, discord.ButtonStyle.success
            button.label = f"{copy.card.name} #{copy.serial}"[:80]
            if all(p.taken_by is not None for p in self.draw.pulls):
                self.stop()
            await interaction.response.edit_message(view=self)
            await interaction.followup.send(f"{interaction.user.mention} takes {copy_line(copy)}",
                                            allowed_mentions=discord.AllowedMentions.none())
        return take


class TradeView(View):
    """Both people must agree to exactly what is shown."""
    def __init__(self, game: Game, a: discord.abc.User, give: list[Copy], b: discord.abc.User, take: list[Copy]):
        super().__init__(timeout=600, only={a.id, b.id})
        self.game, self.a, self.b, self.give, self.take = game, a, b, give, take
        self.add_item(Button("Accept", self.accept, discord.ButtonStyle.success))
        self.add_item(Button("Cancel", self.cancel, discord.ButtonStyle.danger))

    def embed(self, note: str) -> discord.Embed:
        e = embed("Trade", note)
        e.add_field(name=f"{self.a.display_name} gives", value="\n".join(map(copy_line, self.give)) or "nothing")
        e.add_field(name=f"{self.b.display_name} gives", value="\n".join(map(copy_line, self.take)) or "nothing")
        return e

    async def accept(self, interaction: discord.Interaction):
        if interaction.user.id != self.b.id:
            raise GameError(f"Only {self.b.display_name} can accept this trade.")
        self.game.trade(self.a.id, [c.id for c in self.give], self.b.id, [c.id for c in self.take])
        self.freeze()
        await interaction.response.edit_message(content=None, embed=self.embed("Done. The cards have changed hands."), view=self)
        await share_news(interaction, self.a.id)

    async def cancel(self, interaction: discord.Interaction):
        self.freeze()
        await interaction.response.edit_message(content=None, embed=self.embed(f"Cancelled by {interaction.user.display_name}."), view=self)


class OfferView(View):
    def __init__(self, game: Game, owner: int, copies: list[Copy]):
        super().__init__(only={owner}, timeout=120)
        self.game, self.owner, self.copies = game, owner, copies
        self.add_item(Button("Offer them", self.yes, discord.ButtonStyle.danger))
        self.add_item(Button("Keep them", self.no))

    async def yes(self, interaction: discord.Interaction):
        earned = self.game.offer(self.owner, [c.id for c in self.copies])
        self.freeze()
        await interaction.response.edit_message(embed=embed("Offered", f"The fire takes them. You receive **{earned} obols**."), view=None)

    async def no(self, interaction: discord.Interaction):
        self.freeze()
        await interaction.response.edit_message(embed=embed("Kept", "Nothing was offered."), view=None)


class AlbumView(View):
    """One picture page per mythology, chosen from a list."""
    def __init__(self, game: Game, who: discord.abc.User, viewer: int, pantheon: str):
        super().__init__(only={viewer})
        self.game, self.who, self.at = game, who, pantheon
        self.pick = discord.ui.Select(placeholder="Turn to another mythology")
        self.pick.callback = self.turn
        self.add_item(self.pick)

    async def page(self) -> tuple[discord.Embed, discord.File]:
        progress = self.game.progress(self.who.id)
        self.pick.options = [discord.SelectOption(label=PANTHEONS.get(p, p.title()), value=p, description=f"{have} of {total} found", default=p == self.at)
                             for p, (have, total, _) in progress.items()]
        best: dict[str, Copy] = {}
        for c in self.game.collection(self.who.id, self.at):
            old = best.get(c.card.id)
            if old is None or (c.stars, FINISHES.index(c.finish), -c.serial) > (old.stars, FINISHES.index(old.finish), -old.serial):
                best[c.card.id] = c
        cards = sorted(self.game.cards.pantheon(self.at), key=lambda c: (c.tier, c.name))
        slots = [(c, (best[c.id].serial, best[c.id].finish, best[c.id].stars) if c.id in best else None) for c in cards]
        file = await paint(lambda: render.album_page(slots), "album.webp")
        have, total, done = progress[self.at]
        e = embed(f"{self.who.display_name}'s album: {PANTHEONS.get(self.at, self.at.title())}")
        e.set_image(url="attachment://album.webp")
        gone = have - len(best)
        e.set_footer(text=f"{have} of {total} found" + (f", {gone} no longer owned" if gone else "") + (". Set complete!" if done else ""))
        return e, file

    async def turn(self, interaction: discord.Interaction):
        self.at = self.pick.values[0]
        await interaction.response.defer()
        e, file = await self.page()
        await interaction.edit_original_response(embed=e, attachments=[file], view=self)


class Collecting(commands.Cog):
    def __init__(self, bot):
        self.bot = bot
        self.game: Game = bot.game

    @app_commands.command(description="Turn over three cards and keep one")
    async def draw(self, interaction: discord.Interaction):
        draw = self.game.draw(interaction.user.id)
        await interaction.response.defer()
        file = await paint(lambda: render.row([render.card_image(p.card, None, p.finish) for p in draw.pulls]), "draw.webp")
        fans = {u for p in draw.pulls for u in self.game.wishers(p.card)} - {interaction.user.id}
        fans &= self.game.players(interaction.guild_id or 0)
        lines = [f"{interaction.user.mention} draws three cards. They choose first, then anyone may take one of the rest."]
        lines += [f"{FOIL[p.finish]} {p.card.name} is **{p.finish}**!" for p in draw.pulls if p.finish != "plain"]
        lines += [f"💜 {p.card.name} is on your wish list." for p in draw.pulls if p.wished]
        if fans:
            lines.append("Wished for by " + " ".join(f"<@{u}>" for u in sorted(fans)[:5]))
        view = DrawView(self.game, draw)
        draw.made_at = self.game.clock()  # the picture took a moment; start the clock when it is seen
        view.message = await interaction.followup.send("\n".join(lines), file=file, view=view, wait=True)

    @app_commands.command(description="Collect today's free pack and obols")
    async def daily(self, interaction: discord.Interaction):
        gift = self.game.daily(interaction.user.id)
        text = f"**{gift.obols} obols** and a **free pack**. Open it with /pack."
        text += f"\nDay {gift.streak} in a row." + ("" if gift.streak >= 7 else " Each day in a row adds 10 obols, up to 7 days.")
        await interaction.response.send_message(embed=embed("Today's gift", text))

    @app_commands.command(description=f"Open five cards: a free pack if you have one, or {PACK_PRICE} obols")
    @app_commands.describe(mythology=f"Only cards from one mythology, for {PANTHEON_PACK_PRICE} obols, or {PACK_PRICE} in its festival week")
    @app_commands.choices(mythology=PantheonChoice)
    async def pack(self, interaction: discord.Interaction, mythology: app_commands.Choice[str] | None = None):
        uid = interaction.user.id
        owned = self.game.found(uid)
        copies = self.game.open_pack(uid, mythology.value if mythology else None)
        await interaction.response.defer()
        file = await paint(lambda: render.row([render.card_image(c.card, c.serial, c.finish) for c in copies], 420, per_row=3), "pack.webp")
        best = max(copies, key=lambda c: c.card.tier)
        e = embed(f"{interaction.user.display_name} opens a pack",
                  "\n".join(copy_line(c) + (" **new**" if c.card.id not in owned else "") for c in copies), COLOURS[best.card.rarity])
        e.set_image(url="attachment://pack.webp")
        user = self.game.user(uid)
        e.set_footer(text=f"{user['obols']} obols, {user['packs']} free pack{'' if user['packs'] == 1 else 's'} left")
        await interaction.followup.send(embed=e, file=file)

    @app_commands.command(description="Look through a collection")
    @app_commands.describe(member="Whose cards to see. Yours if left out", sort="Which cards come first")
    @app_commands.choices(mythology=PantheonChoice, rarity=RarityChoice, sort=[
        app_commands.Choice(name="Rarest first", value="rarity"), app_commands.Choice(name="Newest first", value="newest"),
        app_commands.Choice(name="By name", value="name"), app_commands.Choice(name="Lowest number first", value="serial")])
    async def collection(self, interaction: discord.Interaction, member: discord.User | None = None,
                         mythology: app_commands.Choice[str] | None = None, rarity: app_commands.Choice[str] | None = None,
                         sort: app_commands.Choice[str] | None = None):
        who = member or interaction.user
        copies = self.game.collection(who.id, mythology and mythology.value, rarity and rarity.value, sort.value if sort else "rarity")
        if not copies:
            raise GameError("There are no cards to show. /draw and /daily are good ways to start.")

        def page(n: int) -> discord.Embed:
            e = embed(f"{who.display_name}'s cards", "\n".join(map(copy_line, copies[n * PER_PAGE:(n + 1) * PER_PAGE])))
            e.set_footer(text=f"{len(copies)} cards, {len({c.card.id for c in copies})} different")
            return e
        view = Pages(-(-len(copies) // PER_PAGE), page, interaction.user.id)
        await interaction.response.send_message(embed=page(0), view=view)
        view.message = await interaction.original_response()

    @app_commands.command(description="See a mythology's cards as an album page, with gaps for the ones to find")
    @app_commands.choices(mythology=PantheonChoice)
    async def album(self, interaction: discord.Interaction, mythology: app_commands.Choice[str] | None = None, member: discord.User | None = None):
        who = member or interaction.user
        progress = self.game.progress(who.id)
        # Without a choice, open at the fullest page that still has gaps.
        at = mythology.value if mythology else max(progress, key=lambda p: (not progress[p][2], progress[p][0]))
        view = AlbumView(self.game, who, interaction.user.id, at)
        await interaction.response.defer()
        e, file = await view.page()
        view.message = await interaction.followup.send(embed=e, file=file, view=view, wait=True)

    @app_commands.command(description="See any card up close")
    @app_commands.autocomplete(name=any_card)
    async def card(self, interaction: discord.Interaction, name: str):
        card = self.game.cards.find(name)
        if card is None:
            raise GameError(f"I don't know a card called “{name}”. Pick one from the list as you type.")
        mine = [c for c in self.game.collection(interaction.user.id) if c.card == card]
        mine.sort(key=lambda c: (-c.stars, ("starlit", "gilded", "plain").index(c.finish), c.serial))
        await interaction.response.defer()
        best = mine[0] if mine else None
        file = await paint(lambda: render.card_image(card, best.serial, best.finish, best.stars) if best else render.card_image(card), "card.webp")
        text = f"{card_line(card)}\n{stats_line(best or card)}\n\n{self.game.copies_of(card)} found so far by everyone."
        text += "\nYou own: " + ", ".join(f"`#{c.serial}`{FOIL[c.finish]}{'★' * c.stars}" for c in mine[:15]) if mine else "\nYou don't own this one yet."
        e = embed(None, text, COLOURS[card.rarity])
        e.set_image(url="attachment://card.webp")
        await interaction.followup.send(embed=e, file=file)

    @app_commands.command(description="How much of each mythology you have found")
    @app_commands.choices(mythology=PantheonChoice)
    async def sets(self, interaction: discord.Interaction, mythology: app_commands.Choice[str] | None = None):
        uid = interaction.user.id
        if mythology:
            found = self.game.found(uid)
            cards = sorted(self.game.cards.pantheon(mythology.value), key=lambda c: (c.tier, c.name))
            text = "\n".join(card_line(c) if c.id in found else f"{GEMS[c.rarity]} *{c.name}*, not found yet" for c in cards)
            await interaction.response.send_message(embed=embed(f"{mythology.name} cards", text))
            return
        lines = []
        for p, (have, total, done) in self.game.progress(uid).items():
            filled = round(10 * have / total)
            lines.append(f"`{'█' * filled}{'░' * (10 - filled)}` **{PANTHEONS.get(p, p.title())}** {have}/{total}{' 🏆' if done else ''}")
        e = embed("Your sets", "\n".join(lines))
        e.set_footer(text=f"Finding every card of a mythology pays {SET_REWARD} obols")
        await interaction.response.send_message(embed=e)

    @app_commands.command(description="Add or remove a card on your wish list, or see the list")
    @app_commands.autocomplete(name=any_card)
    async def wish(self, interaction: discord.Interaction, name: str | None = None):
        uid, note = interaction.user.id, ""
        if name:
            card = self.game.cards.find(name)
            if card is None:
                raise GameError(f"I don't know a card called “{name}”. Pick one from the list as you type.")
            note = f"{card.name} is now on your list.\n\n" if self.game.wish(uid, card) else f"{card.name} is off your list.\n\n"
        lines = [card_line(c) for c in self.game.wishes(uid)] or ["Nothing yet. Use /wish and a card's name."]
        e = embed("Your wish list", note + "\n".join(lines))
        e.set_footer(text="Wishes turn up a little more often in your draws, and you are told when someone else draws one")
        await interaction.response.send_message(embed=e, ephemeral=True)

    @app_commands.command(description="Lock a card so it can't be traded or offered, or unlock it")
    @app_commands.autocomplete(card=my_card)
    async def lock(self, interaction: discord.Interaction, card: str):
        copy = self.game.lock(interaction.user.id, pick_copy(self.game, interaction.user.id, card).id)
        await interaction.response.send_message(f"{copy.label} is now {'locked' if copy.locked else 'unlocked'}.", ephemeral=True)

    @app_commands.command(description="Give a card to someone")
    @app_commands.autocomplete(card=my_card)
    async def gift(self, interaction: discord.Interaction, member: discord.User, card: str):
        if member.bot:
            raise GameError("Bots don't collect cards.")
        copy = self.game.give(interaction.user.id, member.id, pick_copy(self.game, interaction.user.id, card).id)
        await interaction.response.send_message(f"{interaction.user.mention} gives {member.mention} {copy_line(copy)}")
        await share_news(interaction, member.id)

    @app_commands.command(description="See which spare cards you and someone else could swap")
    async def swaps(self, interaction: discord.Interaction, member: discord.User):
        me = interaction.user
        if member.bot or member.id == me.id:
            raise GameError("Choose another person to compare with.")

        def side(giver, taker) -> str:
            wished = {c.id for c in self.game.wishes(taker.id)}
            copies = self.game.swaps(giver.id, taker.id)
            lines = [copy_line(c) + (" 💜" if c.card.id in wished else "") for c in copies[:12]]
            return "\n".join(lines + ([f"and {len(copies) - 12} more"] if len(copies) > 12 else [])) or "nothing spare"
        e = embed("Possible swaps", "Spare copies that the other person doesn't have. 💜 means it is on their wish list.")
        e.add_field(name=f"{me.display_name} could give"[:256], value=side(me, member))
        e.add_field(name=f"{member.display_name} could give"[:256], value=side(member, me))
        e.set_footer(text="Suggest one with /trade")
        await interaction.response.send_message(embed=e, ephemeral=True)

    @app_commands.command(description="Suggest a trade. The other person has to accept")
    @app_commands.describe(give="Your card", want="Their card", give_2="Another of yours", want_2="Another of theirs")
    async def trade(self, interaction: discord.Interaction, member: discord.User, give: str, want: str,
                    give_2: str | None = None, want_2: str | None = None):
        if member.bot or member.id == interaction.user.id:
            raise GameError("Choose another person to trade with.")
        mine = [pick_copy(self.game, interaction.user.id, t) for t in (give, give_2) if t]
        theirs = [pick_copy(self.game, member.id, t, f"{member.display_name} doesn't") for t in (want, want_2) if t]
        if len({c.id for c in mine + theirs}) != len(mine + theirs):
            raise GameError("The same card is in there twice.")
        view = TradeView(self.game, interaction.user, mine, member, theirs)
        await interaction.response.defer()
        file = await paint(lambda: render.row([render.card_image(c.card, c.serial, c.finish, c.stars) for c in mine + theirs], 360), "trade.webp")
        e = view.embed(f"{interaction.user.mention} suggests a trade. {member.mention}, do you accept?")
        e.set_image(url="attachment://trade.webp")
        view.message = await interaction.followup.send(member.mention, embed=e, file=file, view=view, wait=True)

    @trade.autocomplete("give")
    @trade.autocomplete("give_2")
    async def _give(self, interaction, typed: str):
        return await my_card(interaction, typed)

    @trade.autocomplete("want")
    @trade.autocomplete("want_2")
    async def _want(self, interaction: discord.Interaction, typed: str):
        from .cards import fold
        member = getattr(interaction.namespace, "member", None)
        if member is None:
            return []
        hits = [c for c in self.game.collection(member.id) if fold(typed) in fold(c.label) and not c.locked]
        return [app_commands.Choice(name=c.label[:100], value=str(c.id)) for c in hits[:25]]

    @app_commands.command(description="Burn cards for obols. With no card named, burns spare common copies")
    @app_commands.autocomplete(card=my_card)
    async def offer(self, interaction: discord.Interaction, card: str | None = None):
        uid = interaction.user.id
        copies = [pick_copy(self.game, uid, card)] if card else self.game.spares(uid)
        if not copies:
            raise GameError("You have no spare Mortal or Blessed copies to offer. Name a card to offer that one.")
        value = sum(c.offer_value for c in copies)
        lines = [copy_line(c) for c in copies[:20]] + ([f"and {len(copies) - 20} more"] if len(copies) > 20 else [])
        e = embed(f"Offer {len(copies)} card{'' if len(copies) == 1 else 's'} for {value} obols?", "\n".join(lines))
        e.set_footer(text="This can't be undone")
        view = OfferView(self.game, uid, copies)
        await interaction.response.send_message(embed=e, view=view, ephemeral=True)
        view.message = await interaction.original_response()

    @app_commands.command(description="Use spare copies to give a card a star and a better stat")
    @app_commands.autocomplete(card=my_card)
    async def ascend(self, interaction: discord.Interaction, card: str):
        copy = self.game.ascend(interaction.user.id, pick_copy(self.game, interaction.user.id, card).id)
        await interaction.response.defer()
        file = await paint(lambda: render.card_image(copy.card, copy.serial, copy.finish, copy.stars), "card.webp")
        e = embed(f"{copy.card.name} ascends", f"{copy_line(copy)}\n{stats_line(copy)}", COLOURS[copy.card.rarity])
        if copy.stars < len(STAR_COST):
            e.set_footer(text=f"The next star takes {STAR_COST[copy.stars]} spare copies")
        e.set_image(url="attachment://card.webp")
        await interaction.followup.send(embed=e, file=file)

    @app_commands.command(description="Which mythology is celebrated this week")
    async def festival(self, interaction: discord.Interaction):
        p, ends = self.game.festival()
        have, total, _ = self.game.progress(interaction.user.id)[p]
        e = embed(f"The {PANTHEONS.get(p, p.title())} festival",
                  f"Until <t:{int(ends)}:F>, {PANTHEONS.get(p, p.title())} cards turn up {FESTIVAL_WEIGHT} times as often as others of their rarity, "
                  f"and a pack of only them costs {PACK_PRICE} obols instead of {PANTHEON_PACK_PRICE}.\n\nYou have found {have} of {total}.", COLOURS["heroic"])
        cards = sorted(self.game.cards.pantheon(p), key=lambda c: -c.tier)[:3]
        await interaction.response.defer()
        file = await paint(lambda: render.row([render.card_image(c) for c in cards]), "festival.webp")
        e.set_image(url="attachment://festival.webp")
        await interaction.followup.send(embed=e, file=file)

    @app_commands.command(description="Today's three goals and what they pay")
    async def quests(self, interaction: discord.Interaction):
        lines = [f"{'✅' if done else '⬜'} {q.text} ({have}/{q.goal})" for q, have, done in self.game.quests(interaction.user.id)]
        e = embed("Today's quests", "\n".join(lines))
        e.add_field(name="Reward", value=f"{QUEST_REWARD} obols each, and {ALL_DONE_REWARD} more for all three")
        e.add_field(name="New quests", value=f"<t:{(self.game.today + 1) * DAY}:R>")
        await interaction.response.send_message(embed=e, ephemeral=True)

    @app_commands.command(description="Get a private message when your next draw is ready, or stop them")
    async def remind(self, interaction: discord.Interaction):
        on = self.game.toggle_remind(interaction.user.id)
        await interaction.response.send_message("I'll message you each time your draw is ready. Use /remind again to stop." if on
                                                else "No more reminders.", ephemeral=True)

    @app_commands.command(description="Your obols, packs and record")
    async def profile(self, interaction: discord.Interaction, member: discord.User | None = None):
        who = member or interaction.user
        user = self.game.user(who.id)
        copies = self.game.collection(who.id)
        progress = self.game.progress(who.id).values()
        e = embed(who.display_name, f"*{user['title']}*" if user["title"] else None)
        e.set_thumbnail(url=who.display_avatar.url)
        for name, value in (("Obols", user["obols"]), ("Free packs", user["packs"]), ("Cards", len(copies)),
                            ("Found", f"{sum(p[0] for p in progress)}/{len(self.game.cards.all)}"),
                            ("Duels", f"{user['wins']} won, {user['losses']} lost"), ("Trial step", user["trial"]),
                            ("Achievements", f"{sum(f[2] for f in self.game.feats(who.id))}/{len(FEATS)}")):
            e.add_field(name=name, value=str(value))
        if user["next_draw"] > self.game.clock():
            e.add_field(name="Next draw", value=f"<t:{int(user['next_draw'])}:R>")
        else:
            e.add_field(name="Next draw", value="ready")
        await interaction.response.send_message(embed=e)

    @app_commands.command(description="Who leads the way")
    @app_commands.choices(board=[app_commands.Choice(name=b.capitalize(), value=b) for b in Game.BOARDS])
    async def top(self, interaction: discord.Interaction, board: app_commands.Choice[str] | None = None):
        kind = board.value if board else "cards found"
        rows = self.game.top(kind, self.game.players(interaction.guild_id) if interaction.guild_id else None)
        lines = [f"**{i}.** <@{uid}> {n}" for i, (uid, n) in enumerate(rows, 1)] or ["Nobody yet."]
        await interaction.response.send_message(embed=embed(f"Top players in this server: {kind}", "\n".join(lines)),
                                                allowed_mentions=discord.AllowedMentions.none())
