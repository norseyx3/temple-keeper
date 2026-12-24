"""Slash commands. Players need none of them: they only use the button in #welcome."""
from __future__ import annotations

import time

import discord
from discord import app_commands, ui

from . import __version__
from .build import MAX_GAMES, WELCOME, Builder, missing
from .door import SafeView, explain

HELP = """**For the owner**
**/setup** makes the channels, roles and filters. Run it again to repair what is missing.
**/game add**, **/game rename** and **/game close** change which games people can test.
**/welcome** changes the rules text.
**/settings** changes how strict I am.

**For moderators**
**/check** looks at one person, with buttons to hold, remove or ban them.
**/sweep** finds accounts that joined but never came through the door, which are often bots.
**/lockdown** makes everyone new wait for a check.
Decisions wait in the review channel. Everything I do is in the mod-log channel.

**For everyone**
Right-click a message, then Apps, then **Report to moderators**."""


class SetupView(SafeView):
    def __init__(self):
        super().__init__(timeout=600)

    @ui.button(label="Set it up", style=discord.ButtonStyle.success)
    async def go(self, interaction: discord.Interaction, _):
        bot, guild = interaction.client, interaction.guild
        await interaction.response.edit_message(content="Working on it. This takes about a minute.", view=None)
        b = Builder(guild, bot.store)
        try:
            async with bot.building[guild.id]:
                await b.everything()
        except discord.HTTPException as err:
            return await interaction.edit_original_response(content=f"I stopped partway: {err.text or err}\nRun /setup again to carry on from here.")
        staff = bot.store.thing(guild.id, "staff")
        lines = ["**Your server is ready.**", "Made: " + ", ".join(b.made) if b.made else "Nothing was missing."]
        lines += [f"⚠️ {t}" for t in b.trouble]
        lines += [f"Give your helpers the <@&{staff}> role: right-click their name, then Roles.",
                  f"Look at <#{bot.store.thing(guild.id, 'welcome')}>, and use /welcome if you want other rules."]
        await interaction.edit_original_response(content="\n".join(lines)[:2000])


class WelcomeForm(ui.Modal, title="Welcome message"):
    def __init__(self, now: str):
        super().__init__()
        self.box = ui.TextInput(style=discord.TextStyle.paragraph, default=now, max_length=3500, required=False)
        self.add_item(ui.Label(text="Rules and welcome", description="Leave it empty to go back to the original text.", component=self.box))

    async def on_submit(self, interaction: discord.Interaction):
        await interaction.response.defer(ephemeral=True, thinking=True)
        interaction.client.store.set(interaction.guild_id, "welcome", self.box.value.strip())
        await Builder(interaction.guild, interaction.client.store).welcome()
        await interaction.followup.send("Changed.", ephemeral=True)

    async def on_error(self, interaction, error):
        await explain(interaction, error)


class SweepView(SafeView):
    def __init__(self, days: int):
        super().__init__(timeout=600)
        self.days = days

    @ui.button(label="Remove them all", style=discord.ButtonStyle.danger)
    async def go(self, interaction: discord.Interaction, _):
        await interaction.response.edit_message(content="Removing them…", view=None)
        gone = 0
        for member in strangers(interaction.client, interaction.guild, self.days):  # looked up again, in case someone just came in
            try:
                await member.kick(reason=f"Sweep by {interaction.user}: never came through the door")
                gone += 1
            except discord.HTTPException:
                pass
        await interaction.client.record(interaction.guild, None, f"Sweep removed {gone} accounts", f"They never came through the door in {self.days} days.", by=interaction.user)
        await interaction.edit_original_response(content=f"Removed {gone}. Anyone real can join again with an invite.")


def strangers(bot, guild: discord.Guild, days: int) -> list[discord.Member]:
    """People who had `days` days to press the button and did not."""
    player, start = bot.store.thing(guild.id, "player"), bot.store.get(guild.id, "setup_at")
    return [m for m in guild.members if not m.bot and not bot.is_staff(m) and not m.get_role(player) and m.joined_at
            and bot.store.person(guild.id, m.id)["state"] != "held" and time.time() - max(m.joined_at.timestamp(), start) > days * 86400]


def add_commands(bot):
    tree, store = bot.tree, bot.store
    from .bot import decisions, describe

    owner_only = app_commands.default_permissions(manage_guild=True)
    mods_only = app_commands.default_permissions(moderate_members=True)

    async def ready(interaction) -> bool:
        if store.get(interaction.guild_id, "setup_at"):
            return True
        await interaction.response.send_message("Run /setup first.", ephemeral=True)
        return False

    @tree.command(description="How to use Doorkeeper")
    @app_commands.guild_only()
    @mods_only
    async def help(interaction: discord.Interaction):
        await interaction.response.send_message(embed=discord.Embed(title="Doorkeeper", description=HELP, colour=0xC9A227).set_footer(text=f"Version {__version__}"), ephemeral=True)

    @tree.command(description="Make the channels, roles, permissions and filters")
    @app_commands.guild_only()
    @owner_only
    async def setup(interaction: discord.Interaction):
        guild = interaction.guild
        if lacks := missing(guild):
            from .bot import invite_link
            return await interaction.response.send_message(f"I'm missing some permissions: {', '.join(lacks)}.\nOpen this link and choose this server again to fix that:\n"
                                                           f"{invite_link(bot.application_id)}", ephemeral=True)
        text = ("**Here is what I'll do.** I only add what is missing, and I never delete channels, roles or messages in setup.\n"
                "- Make the roles Moderator, Playtester and one for each game.\n"
                "- Make channels for the welcome, announcements, chat, staff, and each game's downloads, bugs, balance and matches.\n"
                "- Lock the front door: people see only #welcome and a trap channel until they agree to the rules and pick games. "
                "**This includes everyone already here and the channels you already have.**\n"
                "- Turn on Discord's filters for spam, slurs, mass pings and invites, and ask new members for a confirmed email.")
        await interaction.response.send_message(text, view=SetupView(), ephemeral=True)

    @tree.command(description="Change the rules and welcome text")
    @app_commands.guild_only()
    @owner_only
    async def welcome(interaction: discord.Interaction):
        if await ready(interaction):
            await interaction.response.send_modal(WelcomeForm(store.get(interaction.guild_id, "welcome") or WELCOME))

    @tree.command(description="Change how strict the door is")
    @app_commands.guild_only()
    @app_commands.describe(new_account_days="Accounts younger than this many days wait for a check (0 turns it off)",
                           remove_automatically="Remove clear scammers at once. When off, they are held for you instead")
    @owner_only
    async def settings(interaction: discord.Interaction, new_account_days: app_commands.Range[int, 0, 365] | None = None, remove_automatically: bool | None = None):
        gid = interaction.guild_id
        if new_account_days is not None:
            store.set(gid, "min_account_days", new_account_days)
        if remove_automatically is not None:
            store.set(gid, "auto_remove", int(remove_automatically))
        await interaction.response.send_message(f"Accounts younger than **{store.get(gid, 'min_account_days')} days** wait for a check.\n"
                                                f"Clear scammers are **{'removed at once' if store.get(gid, 'auto_remove') else 'held for a moderator'}**.", ephemeral=True)

    games = app_commands.Group(name="game", description="Which games people can test", guild_only=True, default_permissions=discord.Permissions(manage_guild=True))

    async def names(interaction: discord.Interaction, typed: str):
        return [app_commands.Choice(name=g.name, value=g.name) for g in store.games(interaction.guild_id) if typed.lower() in g.name.lower()][:25]

    async def change(interaction: discord.Interaction, doing, done: str):
        """Runs one change at a time, then updates the welcome message."""
        async with bot.building[interaction.guild_id]:
            b = Builder(interaction.guild, store)
            await doing(b)
            await b.welcome()
        await interaction.followup.send(done, ephemeral=True)

    @games.command(description="Add a game, with its own role and channels, or reopen a closed one")
    @app_commands.describe(name="The game's name", description="One line that people see when they choose")
    async def add(interaction: discord.Interaction, name: app_commands.Range[str, 1, 40], description: app_commands.Range[str, 1, 100]):
        if not await ready(interaction):
            return
        await interaction.response.defer(ephemeral=True, thinking=True)
        name, old = name.strip(), store.find_game(interaction.guild_id, name)
        if old and old.open:
            return await interaction.followup.send(f"{old.name} is already on the list.", ephemeral=True)
        if not name or len(store.games(interaction.guild_id)) >= MAX_GAMES:
            return await interaction.followup.send(f"A game needs a name, and the menu holds {MAX_GAMES} games. Close one first.", ephemeral=True)

        async def doing(b):
            game = old or store.add_game(interaction.guild_id, name, description)
            game.blurb = description
            await b.game(game)
            if old:
                await b.set_open(game, True)
        await change(interaction, doing, f"{name} is on the list. Its channels are ready.")

    @games.command(description="Take a game off the list. Its channels stay, for reading only")
    @app_commands.autocomplete(name=names)
    async def close(interaction: discord.Interaction, name: str):
        game = store.find_game(interaction.guild_id, name)
        if not game or not game.open:
            return await interaction.response.send_message("There is no open game with that name.", ephemeral=True)
        await interaction.response.defer(ephemeral=True, thinking=True)
        await change(interaction, lambda b: b.set_open(game, False), f"{game.name} is closed. Use /game add with the same name to bring it back.")

    @games.command(description="Give a game a new name, on its role and channels too")
    @app_commands.autocomplete(name=names)
    async def rename(interaction: discord.Interaction, name: str, new_name: app_commands.Range[str, 1, 40]):
        game = store.find_game(interaction.guild_id, name)
        taken = store.find_game(interaction.guild_id, new_name)
        if not game or not new_name.strip() or (taken and taken.id != game.id):
            return await interaction.response.send_message("I can't find that game, or the new name is taken.", ephemeral=True)
        await interaction.response.defer(ephemeral=True, thinking=True)
        await change(interaction, lambda b: b.rename(game, new_name.strip()), f"{name} is now {new_name.strip()}.")

    tree.add_command(games)

    @tree.command(description="Look at one person, and hold, remove or ban them")
    @app_commands.guild_only()
    @mods_only
    async def check(interaction: discord.Interaction, member: discord.Member):
        if not await ready(interaction):
            return
        person = store.person(interaction.guild_id, member.id)
        words = {"held": f"Being held: {person['reason']}", "cleared": "A moderator let them in", "removed": f"Removed before: {person['reason']}"}
        e = describe(member, "About this person", words.get(person["state"], "Nothing against them"))
        if notes := store.notes(interaction.guild_id, member.id):
            e.add_field(name="History", value="\n".join(f"<t:{at}:d> {what}: {why}"[:180] for at, what, why in notes), inline=False)
        if member.bot or bot.is_staff(member):
            return await interaction.response.send_message(embed=e, ephemeral=True)
        await interaction.response.send_message(embed=e, view=decisions(member.id, person["state"] == "held"), ephemeral=True)

    @tree.command(description="Find accounts that joined but never came through the door")
    @app_commands.guild_only()
    @app_commands.describe(days="How long they have had")
    @app_commands.default_permissions(kick_members=True)
    async def sweep(interaction: discord.Interaction, days: app_commands.Range[int, 1, 365] = 7):
        if not await ready(interaction):
            return
        found = strangers(bot, interaction.guild, days)
        if not found:
            return await interaction.response.send_message(f"Nobody has been waiting at the door for more than {days} days.", ephemeral=True)
        some = "\n".join(f"{m.mention} ({discord.utils.escape_markdown(str(m))}), joined {discord.utils.format_dt(m.joined_at, 'R')}" for m in found[:15])
        more = f"\nand {len(found) - 15} more" if len(found) > 15 else ""
        await interaction.response.send_message(f"**{len(found)} accounts** joined more than {days} days ago and never picked a game:\n{some}{more}"[:2000],
                                                view=SweepView(days), ephemeral=True)

    @tree.command(description="Make everyone new wait for a check, or stop doing that")
    @app_commands.guild_only()
    @mods_only
    async def lockdown(interaction: discord.Interaction, on: bool):
        if not await ready(interaction):
            return
        store.set(interaction.guild_id, "lockdown", int(on))
        if not on:
            bot.watch.raid_until.pop(interaction.guild_id, None)
        await interaction.response.send_message("Everyone new now waits for a check." if on else "New people can come in again.", ephemeral=True)
        await bot.record(interaction.guild, None, "Lockdown on" if on else "Lockdown off", "Everyone new waits for a check." if on else "The door works as usual.", by=interaction.user)

    @tree.context_menu(name="Report to moderators")
    @app_commands.guild_only()
    @app_commands.checks.cooldown(3, 300)
    async def report(interaction: discord.Interaction, message: discord.Message):
        if not await ready(interaction):
            return
        await interaction.response.send_message("Thank you. The moderators will look at it.", ephemeral=True)
        target = interaction.guild.get_member(message.author.id)
        view = decisions(target.id, held=False) if target and not target.bot and not bot.is_staff(target) else None
        await bot.record(interaction.guild, target or message.author, "Reported message", f"Reported by {interaction.user.mention}: {message.jump_url}",
                         message.content or "[no text]", view=view, where="review", ping=True)
