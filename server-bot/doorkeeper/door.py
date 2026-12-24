"""The front door: people agree to the rules and pick their games."""
from __future__ import annotations

import logging
import time

import discord
from discord import app_commands, ui

from .guard import judge_arrival


log = logging.getLogger("doorkeeper")


async def explain(interaction: discord.Interaction, error: Exception):
    if isinstance(error, app_commands.CommandOnCooldown):
        text = "You've sent a few already. Please wait a few minutes."
    elif isinstance(error, app_commands.CheckFailure):
        text = "You don't have permission to do that."
    elif isinstance(error, discord.Forbidden):
        text = "Discord didn't let me do that. In Server Settings, Roles, my role must be above the others, and /setup lists any permission I'm missing."
    else:
        log.error("Something went wrong", exc_info=error)
        text = "Something went wrong. The black window has the details."
    try:
        if interaction.response.is_done():
            await interaction.followup.send(text, ephemeral=True)
        else:
            await interaction.response.send_message(text, ephemeral=True)
    except discord.HTTPException:
        pass


class SafeView(ui.View):
    """Buttons that tell people when something went wrong."""

    async def on_error(self, interaction, error, item):
        await explain(interaction, error)


class DoorView(SafeView):
    """The button in #welcome. It keeps working after a restart."""

    def __init__(self):
        super().__init__(timeout=None)

    @ui.button(label="Agree and pick games", style=discord.ButtonStyle.success, custom_id="door:open")
    async def open(self, interaction: discord.Interaction, _):
        bot, guild, member = interaction.client, interaction.guild, interaction.user
        if bot.store.person(guild.id, member.id)["state"] == "held":
            return await interaction.response.send_message(WAIT, ephemeral=True)
        games = bot.store.games(guild.id)
        if not games:
            await interaction.response.defer(ephemeral=True)
            return await interaction.followup.send(await enter(bot, member, []), ephemeral=True)
        mine = {r.id for r in member.roles}
        await interaction.response.send_message("Which games do you want to test? Pick as many as you like.",
                                                view=PickView(games, mine), ephemeral=True)


class PickView(SafeView):
    def __init__(self, games=(), mine=frozenset()):
        super().__init__(timeout=None)
        if games:
            self.pick.options = [discord.SelectOption(label=g.name[:100], description=g.blurb[:100] or None, value=str(g.id), default=g.role in mine)
                                 for g in games]
            self.pick.max_values = len(games)

    @ui.select(custom_id="door:pick", placeholder="Choose your games", min_values=0, max_values=1, options=[discord.SelectOption(label="-")])
    async def pick(self, interaction: discord.Interaction, _):
        await interaction.response.defer()
        chosen = [int(v) for v in interaction.data.get("values", []) if v.isdigit()]
        text = await enter(interaction.client, interaction.user, chosen)
        await interaction.edit_original_response(content=text, view=None)


WAIT = "Thanks! A moderator needs to check your account first. You don't have to do anything, and you'll see the rest of the server once they have."


async def enter(bot, member: discord.Member, chosen: list[int]) -> str:
    """Lets someone in with the games they chose, or puts them in line for a check."""
    guild, store = member.guild, bot.store
    player = store.thing(guild.id, "player")
    person = store.person(guild.id, member.id)
    if person["state"] == "held":
        return WAIT
    if not member.get_role(player) and not bot.is_staff(member):
        now = time.time()
        why = judge_arrival(name=f"{member.name} {member.global_name or ''} {member.nick or ''}", account_days=(now - member.created_at.timestamp()) / 86400,
                            min_days=store.get(guild.id, "min_account_days"), spammer=member.public_flags.spammer, state=person["state"],
                            closed=bool(store.get(guild.id, "lockdown")) or bot.watch.raid(guild.id, now))
        if why:
            await bot.hold(member, why, picks=chosen, at_door=True)
            return WAIT
    await give_games(bot, member, chosen)
    names = [f"**{g.name}** (<#{store.thing(guild.id, f'game{g.id}-downloads')}>)" for g in store.games(guild.id) if g.id in chosen]
    if names:
        return f"You're in! You're testing {', '.join(names)}. Press the button again any time to change this."
    return "You're in, with no games picked. Press the button again any time to choose some."


async def give_games(bot, member: discord.Member, chosen: list[int]):
    """Only ever touches the Playtester role and the open games' roles."""
    guild, store = member.guild, bot.store
    have, games = {r.id for r in member.roles}, store.games(guild.id)
    add = {store.thing(guild.id, "player")} | {g.role for g in games if g.id in chosen}
    drop = {g.role for g in games if g.id not in chosen}
    if new := add - have - {0}:
        await member.add_roles(*map(discord.Object, new), reason="Picked at the door")
    if old := drop & have:
        await member.remove_roles(*map(discord.Object, old), reason="Changed their games")
