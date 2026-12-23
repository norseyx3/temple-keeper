# Writing for Votive Hearts

Everything people say is in `story/`. One file per person in `story/people/`; the file name is their short name.
**To add someone new:** write their file, and add pictures called `art/portraits/<name>_<mood>.png`. No code needed.

## The top of a file

```
name: Pyle
title: spirit of the Gate
kind: thing                (thing, monster, god or mortal; things show as an opening eye, the rest stand in the room)
pronouns: they/them
place: gate                (gate hall market dorm grove shrine forge gallery labyrinth cove throne rooftop)
spot: 560 350 480 330      (where to click, on a 1600x900 picture: left, top, width, height)
color: d9b89a              (colour of their name)
glimpse: The Gate itself   (shown before you've met)
blurb: One line for the Frieze.
```

## Scenes

`== pyle.1` starts scene 1. Scenes 1 to 5 play in order, one a day. Scene 5 must reach an ending.
After an ending these play in turn: `pyle.love_1`, `pyle.love_2`..., `pyle.friend_1`..., `pyle.spurned_1`...
`pyle.date_1`, `pyle.date_2`... are evenings out, for lovers and friends. They cost a drop of nectar and come round again.
Inside one, `@if loved` tells a lover from a friend.

```
The rain has stopped.                     narration
pyle: You may go through.                 speech
pyle shy: You always may.                 speech with a mood
you: Thanks.                              you, the player
* A choice.                               choices in a row make one menu
    @love 2                               what happens (indent by 4 spaces)
    pyle laugh: Oh!
* A brave choice. [if courage >= 3]       only if true
```

Moods: neutral, smile, laugh, sad, angry, shy, surprised. Put `*stars*` round a word for emphasis.

| Command | What it does |
|---|---|
| `@love 1` `@trust 1` `@spite 1` | How this person feels about you |
| `@courage` `@wit` `@warmth` `@mischief` | Your own virtues go up |
| `@ending love` (or `friend`, `spurned`) | Their story ends this way |
| `@if ...` `@elif ...` `@else` | Lines underneath, indented, only play if true |
| `@set mark` | Remember something; test it later with `@if mark` |
| `@game bones` | Plays a small game (bones, stars, maze, orange, lyre, nothing). Then test `result`: 0 badly, 1 fine, 2 very well |
| `@show doros smile`, `@hide doros` | Someone else comes in or leaves |
| `@bg grove` | Change the picture behind |
| `@shake`, `@sound click` | Shake the screen, play a sound |

`story/overheard.txt` holds people talking to each other (`heard.<place>.<name>`), and `story/letters.txt` holds the
morning letters (`letter.<name>`). Each plays once. A first line `@needs hermes.met and pyle.met` says when.

In conditions: `loves` and `friends` count endings; `love`, `trust`, `spite`, the four virtues, `day`, `lamps`, and about other people `hermes.met`,
`hermes.loved`, `hermes.friend`, `hermes.close` (either), `hermes.spurned`.

For the player: `{name}`, `{they}`, `{them}`, `{their}`, `{theirs}`, `{themself}`, `{are}`, `{have}`, and `{s}` as in
"{they} walk{s}". A capital, `{They}`, starts a sentence.

Check your work: `godot --headless --script res://tests/check.gd` names the file and line of anything wrong.

## Presents, letters, gossip and events

- `likes: fig shell` in a person's header names the presents they love. The full list is `GIFTS` in scripts/game.gd; pictures are in art/gifts/.
  Their answers are in story/gifts.txt: `x.gift_like` and `x.gift_other`. `{gift}` is the thing they were given.
- `story/letters.txt`: one can arrive each morning. `story/overheard.txt`: `heard.<place>.<name>`, one a day.
- `story/calendar.txt`: `event.<name>`, things that happen to everyone. They come before letters.
- All of these can start with `@needs`, such as `@needs day >= 6 and ligeia.met`, and each plays once.
- `side: right` in a header makes that person stand on the right when they join somebody else's scene.
