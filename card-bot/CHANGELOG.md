# Votive changelog

Newest first. Times are UTC.

## 0.9.1 (2026-12-23)

- Your own art can now replace every picture, not only the cards: bosses, the five frames, the gilded and starlit shine, the mythology and stat symbols, the star and the card outline. The names are in the art guide.
- Small pictures count as pixel art and are made bigger with crisp edges.
- "Check My Art.bat" shows how your pictures look on finished cards, without Discord or a token.

## 0.9.0 (2026-12-23)

- `/swaps`: pick a friend and see which spare cards each of you could give the other, with wished-for ones first.
- New pictures for 16 cards and 5 bosses that looked too much like another one. The Morrigan, Ceridwen, Mayari and Morgan le Fay are among them.

## 0.8.0 (2026-12-23)

- `/festival`: every week celebrates one mythology. Its cards turn up four times as often as others of their rarity, and a pack of only them costs the same as an ordinary one. All sixteen take their turn.

## 0.7.0 (2026-12-23)

- `/album`: a picture page for each mythology, with your cards in colour and shadows for the ones you still need.
- The trials are now climbs. Each win offers three gifts, such as +1 Might for the whole team or silence for the next guardian's boons. Take one and go on, or stop. A climb lasts until you lose, and you get three a day instead of five single fights.
- Every tenth step is held by a champion: one mythology's great god with two of its people.

## 0.6.0 (2026-12-23)

- 48 new cards from four more mythologies: Korean, Filipino, Basque and Arthurian. That makes 192 cards from sixteen.
- Their boons in duels: Long Patience, Kinship, Old Stones and The Quest. Kinship is the first that rewards building a team from one mythology.
- Four more server bosses: Bulgasari, Minokawa, the Dragon of Aralar and Twrch Trwyth. Sixteen in all.
- The Greek boon, Hubris, was the weakest. It now gives +3.

## 0.5.1 (2026-12-23)

A round of bug hunting, with a new test in which four pretend players do ten thousand random things.

- Fixed: the bot could slowly fill hundreds of megabytes of memory with finished cards.
- Fixed: a card could gain a star while it was for sale.
- Old buttons, such as ones from before a restart, now say so instead of failing without a word.
- Starting the bot twice by accident is refused, and a missing internet connection is explained.

## 0.5.0 (2026-12-23)

- Wandering cards: now and then a card with no name appears in a channel, and the first person to name it keeps it. Small spelling slips are forgiven. Someone who manages the server turns this on with `/wander` and a channel.
- Two more achievements, for naming wandering cards.

## 0.4.1 (2026-12-23)

- Collecting takes longer. In a simulated month, someone who plays a few minutes a day used to find nearly every card. Divine and Primordial cards are rarer now, and a pack costs 300 obols instead of 150.
- Offering a Divine or Primordial card pays more.

## 0.4.0 (2026-12-23)

- `/market`, `/sell` and `/unsell`: sell cards to others in your server for obols. A twentieth of the price is kept back.
- `/feats`: 23 achievements that pay obols and give a title. `/title` shows one on your profile.
- Cards on the market can't be offered, traded, ascended or put on a team until you take them back.

## 0.3.0 (2026-12-23)

- 48 new cards from four more mythologies: Chinese, Finnish, Persian and Welsh. That makes 144 cards from twelve.
- Each new mythology has its own boon in duels: Harmony, Old Songs, Royal Glory and Shapechange.
- Four more server bosses: Gonggong, Surma, the White Div and Ysbaddaden.
- A stat of 10 no longer touches its label on the card.

## 0.2.0 (2026-12-23)

- `/quests`: three small goals a day, different for every player. Each pays 40 obols, and finishing all three pays 60 more.
- `/boss`: a monster the whole server fights together. Everyone can strike every four hours with their team, and everyone who struck is paid when it falls. There are eight of them, each with its own picture, a weak spot, and old enemies among the cards.
- `/remind`: a private message when your next draw is ready.
- Leaderboards and wish pings only count people who play in your server.

## 0.1.0 (2026-12-23)

The first playable version.

- 96 cards from eight mythologies: Greek, Norse, Egyptian, Celtic, Mesopotamian, Japanese, Slavic and Aztec. Each has its own picture, title, line of lore and three stats.
- Five rarities: Mortal, Blessed, Heroic, Divine and Primordial. Any card can also turn up gilded or starlit.
- `/draw` turns over three cards. You pick first, then anyone may take one of the rest.
- `/daily`, `/pack`, `/collection`, `/card`, `/sets`, `/wish`, `/profile` and `/top`.
- `/trade`, `/gift` and `/lock`. Trades need both people and happen all at once or not at all.
- `/offer` burns spares for obols. `/ascend` turns spares into stars.
- `/team`, `/duel` and `/trial`: three-round contests. Each mythology has its own boon, and a weight limit keeps common cards useful.
- Your own art replaces any card's picture when you drop it in `my-files/art`.
- The save file is copied every six hours and kept for a week.
