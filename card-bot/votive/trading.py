"""Commands for the market, achievements and titles."""
from __future__ import annotations

import discord
from discord import app_commands
from discord.ext import commands

from .collecting import PantheonChoice, RarityChoice, my_card, pick_copy
from .feats import FEATS
from .game import MARKET_FEE, MARKET_TOP, Copy, Game, GameError
from .ui import Button, Pages, View, copy_line, embed

STALLS = 5


class Stalls(Pages):
    """The market, five cards to a page, each with a button to buy it."""
    def __init__(self, game: Game, goods: list[tuple[Copy, int]], owner: int):
        self.game, self.goods = game, goods
        super().__init__(-(-len(goods) // STALLS), self.page, owner)

    def shown(self, n: int):
        return self.goods[n * STALLS:(n + 1) * STALLS]

    def page(self, n: int) -> discord.Embed:
        e = embed("Market", "\n".join(f"{copy_line(c)}\n-# {p} obols, sold by <@{c.owner}>" for c, p in self.shown(n)))
        e.set_footer(text=f"{len(self.goods)} for sale in this server. Sell your own with /sell")
        return e

    def refresh(self):
        super().refresh()
        for item in [i for i in self.children if getattr(i, "stall", False)]:
            self.remove_item(item)
        for copy, price in self.shown(self.at):
            b = Button(f"{copy.card.name[:40]} for {price}", self.buyer(copy, price), discord.ButtonStyle.success, row=1)
            b.stall = True
            self.add_item(b)

    def buyer(self, copy: Copy, price: int):
        async def ask(interaction: discord.Interaction):
            have = self.game.user(interaction.user.id)["obols"]
            sure = View(timeout=60)
            sure.add_item(Button(f"Pay {price} obols", self.payer(copy, price), discord.ButtonStyle.success))
            await interaction.response.send_message(f"Buy {copy_line(copy)} for {price} obols? You have {have}.", view=sure, ephemeral=True)
        return ask

    def payer(self, copy: Copy, price: int):
        async def pay(interaction: discord.Interaction):
            seller = copy.owner
            bought, _ = self.game.buy(interaction.user.id, copy.id, price)
            await interaction.response.edit_message(content=f"{copy_line(bought)} is yours.", view=None)
            await interaction.followup.send(f"{interaction.user.mention} buys {copy_line(bought)} from <@{seller}> for {price} obols.",
                                            allowed_mentions=discord.AllowedMentions(users=[discord.Object(seller)]))
        return pay


class Trading(commands.Cog):
    def __init__(self, bot):
        self.bot = bot
        self.game: Game = bot.game

    @app_commands.command(description="See what other players in this server are selling")
    @app_commands.guild_only()
    @app_commands.choices(mythology=PantheonChoice, rarity=RarityChoice)
    async def market(self, interaction: discord.Interaction, mythology: app_commands.Choice[str] | None = None,
                     rarity: app_commands.Choice[str] | None = None):
        goods = self.game.market(interaction.guild_id, mythology and mythology.value, rarity and rarity.value)
        if not goods:
            raise GameError("Nothing like that is for sale here. Put up a card of your own with /sell.")
        view = Stalls(self.game, goods, interaction.user.id)
        await interaction.response.send_message(embed=view.page(0), view=view)
        view.message = await interaction.original_response()

    @app_commands.command(description=f"Put a card on this server's market. {MARKET_FEE:.0%} of the price goes to the temple")
    @app_commands.guild_only()
    @app_commands.autocomplete(card=my_card)
    async def sell(self, interaction: discord.Interaction, card: str, price: app_commands.Range[int, 1, MARKET_TOP]):
        copy = self.game.sell(interaction.user.id, pick_copy(self.game, interaction.user.id, card).id, price, interaction.guild_id)
        await interaction.response.send_message(f"{interaction.user.mention} puts {copy_line(copy)} on the /market for **{price} obols**.")

    @app_commands.command(description="Take a card back from the market")
    async def unsell(self, interaction: discord.Interaction, card: str):
        copy = self.game.unsell(interaction.user.id, pick_copy(self.game, interaction.user.id, card).id)
        await interaction.response.send_message(f"{copy.label} is back in your collection.", ephemeral=True)

    @unsell.autocomplete("card")
    async def _mine(self, interaction: discord.Interaction, typed: str):
        goods = self.game.market(interaction.guild_id or 0, seller=interaction.user.id)
        return [app_commands.Choice(name=f"{c.label} for {p}"[:100], value=str(c.id)) for c, p in goods if typed.casefold() in c.label.casefold()][:25]

    @app_commands.command(description="Your achievements and how close the next ones are")
    async def feats(self, interaction: discord.Interaction, member: discord.User | None = None):
        who = member or interaction.user
        rows = self.game.feats(who.id)
        lines = [f"✅ **{f.title}**: {f.text}" if done else f"⬜ **{f.title}**: {f.text} ({have}/{f.goal}), {f.reward} obols" for f, have, done in rows]
        e = embed(f"{who.display_name}'s achievements", "\n".join(lines))
        e.set_footer(text=f"{sum(r[2] for r in rows)} of {len(rows)}. Wear a title you have earned with /title")
        await interaction.response.send_message(embed=e)

    @app_commands.command(description="Wear a title you have earned, or none")
    async def title(self, interaction: discord.Interaction, title: str | None = None):
        chosen = next((f.id for f in FEATS if title in (f.id, f.title)), title)
        worn = self.game.set_title(interaction.user.id, chosen)
        await interaction.response.send_message(f"You are now known as **{worn}**." if worn else "You wear no title now.", ephemeral=True)

    @title.autocomplete("title")
    async def _titles(self, interaction: discord.Interaction, typed: str):
        return [app_commands.Choice(name=f.title, value=f.id) for f, _, done in self.game.feats(interaction.user.id)
                if done and typed.casefold() in f.title.casefold()][:25]
