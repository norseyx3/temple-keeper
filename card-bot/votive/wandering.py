"""Cards that turn up on their own in a channel. The first to name one keeps it."""
from __future__ import annotations

import logging

import discord
from discord import app_commands
from discord.ext import commands, tasks

from . import render
from .game import Game, Pull
from .ui import COLOURS, Button, View, copy_line, embed, paint, say_error, share_news

log = logging.getLogger("votive")


class Guess(discord.ui.Modal, title="Who is this?"):
    name = discord.ui.TextInput(label="Name", placeholder="Accents and small slips don't matter", max_length=60)

    def __init__(self, game: Game, message: discord.Message):
        super().__init__(timeout=300)
        self.game, self.message = game, message

    async def on_submit(self, interaction: discord.Interaction):
        copy = self.game.guess(interaction.user.id, interaction.guild_id, self.message.id, self.name.value)
        if copy is None:
            await interaction.response.send_message("That isn't it. You can try again.", ephemeral=True)
            return
        await interaction.response.defer()
        file = await paint(lambda: render.card_image(copy.card, copy.serial, copy.finish), "card.webp")
        e = embed(f"It was {copy.card.name}", f"{interaction.user.mention} named it and keeps {copy_line(copy)}", COLOURS[copy.card.rarity])
        e.set_image(url="attachment://card.webp")
        await interaction.edit_original_response(embed=e, attachments=[file], view=None)
        await share_news(interaction)

    async def on_error(self, interaction: discord.Interaction, error: Exception):
        await say_error(interaction, error)


class WanderView(View):
    """Has no time limit and a fixed id, so the button still works after a restart."""
    def __init__(self, game: Game):
        super().__init__(timeout=None)
        self.game = game
        self.add_item(Button("Name it", self.ask, discord.ButtonStyle.primary, custom_id="votive:name-it"))

    async def ask(self, interaction: discord.Interaction):
        self.game.visit(interaction.user.id, interaction.guild_id)
        await interaction.response.send_modal(Guess(self.game, interaction.message))


class Wandering(commands.Cog):
    def __init__(self, bot):
        self.bot = bot
        self.game: Game = bot.game

    def start(self):
        self.bot.add_view(WanderView(self.game))
        self.walk.start()

    async def cog_unload(self):
        self.walk.cancel()

    @tasks.loop(minutes=1)
    async def walk(self):
        for server, channel, pull in self.game.wanderers_due():
            try:
                message = await self.post(channel, pull)
                self.game.wander_posted(server, message.id)
            except discord.HTTPException as error:
                log.warning("A wandering card could not appear in channel %s: %s", channel, error)
                self.game.wander_posted(server, None)

    @walk.before_loop
    async def _ready(self):
        await self.bot.wait_until_ready()

    async def post(self, channel: int, pull: Pull) -> discord.Message:
        file = await paint(lambda: render.riddle_image(pull.card, pull.finish), "riddle.webp")
        e = embed("A card has wandered in", "The first to name it keeps it.", COLOURS[pull.card.rarity])
        e.set_image(url="attachment://riddle.webp")
        return await self.bot.get_partial_messageable(channel).send(embed=e, file=file, view=WanderView(self.game))

    @app_commands.command(description="Choose the channel where nameless cards turn up, or leave it out to stop them")
    @app_commands.guild_only()
    @app_commands.default_permissions(manage_guild=True)
    async def wander(self, interaction: discord.Interaction, channel: discord.TextChannel | None = None):
        if channel and not channel.permissions_for(interaction.guild.me).send_messages:
            await interaction.response.send_message(f"I'm not allowed to post in {channel.mention}. Change that in the channel's permissions, then try again.",
                                                    ephemeral=True)
            return
        self.game.set_wander(interaction.guild_id, channel and channel.id)
        await interaction.response.send_message(f"Cards will turn up in {channel.mention}. The first one comes within a minute, then a few hours after each is named."
                                                if channel else "Cards will no longer turn up on their own.", ephemeral=True)
