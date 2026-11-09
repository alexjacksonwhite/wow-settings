AppelSwingsForever
==================

Swing timers, an Auto Shot bar, a range check and a castbar, made for
WoW Forever. I play a hunter, so the ranged bar is where most of the work
went, but the melee bars work for everyone.

Type /asf in game to open the options.


Getting started
---------------

Drop the AppelSwingsForever folder into
  World of Warcraft\_forever_\Interface\AddOns\
and log in. The bars show up in the middle of the screen.

To move things around, type /asf edit (or open the options). Every bar can
be dragged, and bars snap to each other and to the screen edges when you
let go. Close the options when you're done.

If you want a quick look without tweaking anything, pick one of the styles
in the options. Be aware that switching style resets all your
settings to that style's defaults. If you only want to change one bar, use
that bar's own Bar style setting instead.


The ranged bar (how to read it)
-------------------------------

This is the part worth understanding, because it's what helps you weave
and move without clipping shots.

  The fill
    Fills up over your Auto Shot reload. When it's full the shot is due.

  The Auto Shot line
    The vertical line near the right end. Past this point Auto Shot is
    "winding up", and moving will hold the shot back. So: you can move
    freely while the fill is left of the line, and you need to be standing
    still by the time it reaches it. The line already accounts for your
    latency, so it's the real last moment to stop, not just the windup.
    It moves with your haste (quiver, Quick Shots, Rapid Fire).

  The move line (optional, Ranged page)
    A light blue line just before the end. If you stood still through the
    reload, you can start moving again once the fill passes it and the shot
    will still go off. It only shows when you haven't moved since the last
    shot, because after a stop the timing isn't reliable enough to trust it.

  The windup zone
    Past the Auto Shot line the fill only grows while you stand still. If
    you move, it drops back to the line. That's on purpose: it shows you the
    shot isn't coming until you stop.

  When a shot is late
    If you moved too late or a try failed, the fill drops back to the
    Auto Shot line and waits there. Once you stand still it fills again
    over the windup, from the moment you stop, and lands on the shot. If
    the shot only comes with the game's next try, the bar waits full for
    it. If tries keep failing while you stand still (out of range, facing
    away), the bar waits at the line until the next try instead.

  Clip timer (optional)
    After every shot it shows how late that shot was compared to a perfect
    rotation: green is fine, orange from 0.25s, red from 0.50s.

A couple of Forever-specific things:
  - Every melee swing restarts your Auto Shot reload. The bar follows that.
    You can turn it off with "Melee resets bar" on the Ranged page.
  - Feign Death restarts the reload when you get up.


Melee bars
----------

Main hand and off hand. The off-hand bar only shows if you're actually
holding an off-hand weapon.

  - Heroic Strike, Cleave and Maul change the bar's colour while they're
    queued, so you can see your next swing will be the ability. Hunters can
    turn this on for Raptor Strike too.
  - When you parry, the bar speeds up like the game does (40% sooner, never
    below 20%). Forever reports parries late, so the addon works out when
    the parry really happened. It gets this right most of the time.
  - Slice and Dice speeds up the swing that's already running.


Other bars
----------

  Range check
    A strip showing which range band your target is in (melee, dead zone,
    shooting range, too far), plus a yards readout that gets more precise
    the longer you fight the same target.

  Enemy swing
    Shows when your target's next swing will land. It only works on NPCs,
    and it needs to see a few hits first ("learning"). It dims when more
    than one enemy is hitting you, since it can't tell whose hits are whose.
    Toggle it with /asf mob.

  Castbar, power bar, health bar
    Plain versions you can style the same way as the swing bars.


Profiles and sharing
--------------------

On the Profiles page you can save setups, switch between them, and export
your settings as a string to send to someone. Importing one asks before it
overwrites anything, and saves it as a profile first.


Slash commands
--------------

  /asf                 open or close the options
  /asf edit            open the options in edit mode, to move bars around
  /asf mob             turn the enemy swing bar on or off
  /asf log             print a line per Auto Shot (and parries) to chat,
                       showing how far off the bar was. Run it again to stop.
  /asf windup          show the windup and latency numbers the bar is using
  /asf windup 0.55     change the base windup (default 0.5)
  /asf windup reset    back to 0.5
  /asf lag 0-100       extra milliseconds added to latency compensation,
                       if the Auto Shot line feels a little early or late
  /asf yards           what the yards readout knows right now
  /asf yards offset N  shift the yards readout by N if it's always off
  /asf yards reset     forget the learned shot flight times


Things to know
--------------

Forever hides a lot of combat information from addons, especially in
dungeons and raids (your mana, buffs, the combat log, sometimes target
names). The addon is built around that and works with what it can still
see, so in a few cases it's an estimate rather than an exact reading. If a
value is hidden it just skips it instead of throwing errors.

Haste other than Quick Shots (Rapid Fire, for example) isn't picked up in
the middle of a reload, only from the next shot on. You'll rarely notice,
it's about a tenth of a second.


Found a problem?
----------------

The most useful thing you can send me is the chat output of /asf log
around the moment it went wrong, plus what you were doing (moving,
spamming Auto Shot, switching targets). If you get a Lua error, the error
text itself helps a lot too.

Have fun, and good hunting.
- Appel
