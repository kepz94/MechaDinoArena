# Dilo Parts Rework films v0.1 page data (MDA-639). Plain game copy, no em dashes.
NOVA = {
 "id": "nova", "c": "#5fe8ff", "name": "Barb Nova", "was": "Spine Burst", "slot": "button · defense",
 "does": "0.42 s after the press, ring 1: 12 spines all round, 7 damage each, and everything within 14 studs is knocked back 14 studs. 0.4 s later, ring 2: 12 more spines, 7 each, and everything hit is slowed 30% for 1.5 s. Range 44, cooldown 12 s.",
 "nowtxt": "the Barb Crown on the hood",
 "opts": [
  {"l": "A", "rec": True, "name": "Nova Carousel", "where": "back",
   "design": "A two-deck rotary barb turret on a bolted saddle on the back, with two hoppers and feed hoses. A hydraulic ram lifts it, then the decks spin the opposite ways: the lower deck holds ring 1's 12 barbs, the upper deck holds ring 2's 12 barbs, so you can see what's coming.",
   "anim": "The ram snaps up with an overshoot and the decks spin up while the Dilo braces: a low crouch with the feet planted, the nose down and the tail up, then a shiver. Ring 1: the lower deck fires, the turret kicks down, the Dilo rears back with a roar and the tail whips down. Ring 2: the upper deck fires with a smaller kick. Neck, head and tail settle, then the barbs slide back out and the ram lowers.",
   "fx": "A dashed ring on the ground marks the 14-stud knockback zone during the wind-up. Ring 1 is white: a flash, barbs with trails, a shock wall out to 14 studs, a dust ring and camera shake; the raptors hop, tumble and skid 14 studs (7). Ring 2 is cyan frost: a frost ring runs out to 44 studs, and slowed raptors get spinning cyan shackles at the feet, ice crystals and a slower stride (SLOWED 30% 1.5 S). The barbs stay stuck in the ground and fade.",
   "game": "In-game camera, 70 studs behind, ring 1"},
  {"l": "B", "name": "Quill Ridge", "where": "back + tail",
   "design": "Six armoured vertebra pods down the spine and tail, each with a pair of hinged quill fins and a glowing core, fed by a glowing line from a tank behind the shoulders. At rest the fins lie swept back; on the press they bristle up like a porcupine.",
   "anim": "The Dilo hunches and snarls and the fins snap up in a wave from tail to neck, then a shiver. Ring 1: a wet-dog shake throws the body one way, the neck and head lag behind and the tail swings against it. It snaps back the other way, and ring 2 fires on the next snap. The shake dies out, the barbs reload and the fins fold back from neck to tail.",
   "fx": "Same two rings as A (white knockback, cyan frost slow), but the barbs fountain up and over from the fins and rain down all round, with sparks spraying off the fin crests at each snap.",
   "game": "In-game camera, 70 studs behind, ring 1"},
  {"l": "C", "name": "Stomp Spurs", "where": "legs",
   "design": "On each leg: a tank on the hip, an armoured haunch plate, a stomp ram along the thigh and a spur collar at the ankle that holds 12 barbs and spins. Ring 1 comes from the left foot, ring 2 from the right.",
   "anim": "The weight shifts onto the right leg and the left knee comes up high while the body rears back and the arms spread. The foot slams down for ring 1: the knees take the load, the body pitches forward and the neck and tail whip. The right knee comes up and stomps for ring 2, then it settles.",
   "fx": "Same two rings as A, with the barbs skimming flat over the ground from the ankles. Each stomp cracks the ground with glowing seams and throws up a dust burst and chips. Lifting the knee is itself the warning for enemies.",
   "game": "In-game camera, 70 studs behind, ring 1"},
 ]}

WAKE = {
 "id": "wake", "c": "#8cff1a", "name": "Venom Wake", "was": "Spring Jets", "slot": "button · speed",
 "does": "Dash at once, as now (65 studs at full power, up to 3 charges, 4.2 s each). Every dash leaves a poison trail 4 studs wide for 5 s: anything on it gets the Dilo's venom and is slowed 30% while on it and for 1 s after.",
 "nowtxt": "the Tail Booster on the tail root",
 "opts": [
  {"l": "A", "rec": True, "name": "Venom Ramjets", "where": "hips", "c": "#8cff1a",
   "design": "Two big ramjet pods on the hips, each on a bolted strut. Each pod has an intake fan, a venom sight glass and capsule, a fin and a flared nozzle that ends in an 8-petal iris. The nozzles tilt, and the iris opens up to flip into a reverser to brake.",
   "anim": "Before the dash it stands alert and glances back at the raptor; the fans spin up and the petals pinch. On the press the petals snap open, the nozzles tip down and it leans hard forward with the legs driving back, hovering just off the ground. To brake, the petals swing out as reversers, the pods rock back, the heels hit and skid and the body pitches back; the knees take the load and neck, tail and arms whip and settle. Then it hop-turns to face the raptor and hisses.",
   "fx": "Twin flame cones with shock diamonds, an ignition flash, a blast ring, dust, afterimages and speed lines. Skid marks at the stop. The trail is a scorched strip with glowing edges, flickering green flames, embers and fumes. The raptor charges into it: VENOM, SLOWED 30%, +1 S, venom ticks, and it stops short and roars. The trail dies out in a puff line at 5 s.",
   "game": "In-game camera, 70 studs behind, at the stop"},
  {"l": "B", "name": "Spur Strikers", "where": "legs", "c": "#4dff6a",
   "design": "On each leg: a thigh plate with a glass venom canister, a hydraulic ram along the calf whose rod punches out, and a hinged venom spur in the heel that drops to cut the ground.",
   "anim": "A deep crouch with the rams pulling in, then the rams kick it off in a low hop. The legs swing under, the spurs drop and it skates on its heel spurs with a little wobble, then the spurs dig in, the legs brace and it leans back to stop. The knees load and settle and the spurs fold away.",
   "fx": "The kick cracks the ground with glowing slots and throws clods and vent puffs. Sparks and venom spit from the spur tips while it skates, and a bow wave of venom and clods is thrown ahead at the stop. The trail is glossy sludge with live veins between two glowing furrows, bubbles that swell and pop, and low gas.",
   "game": "In-game camera, 70 studs behind, at the stop"},
  {"l": "C", "name": "Wake Boom", "where": "tail", "c": "#6dff4a",
   "design": "A glass venom tank strapped on the tail, a coil-spring catapult sleeve with six sliding coils, and a spray boom on the tail end: two hinged arms with three nozzles each, folded along the tail at rest and swung out to a 4-stud T that is exactly the trail's width.",
   "anim": "The tail cocks up and the coils squeeze, then the tail slams the ground behind and the coils fire it into a low bound with the legs tucked. The boom snaps open in the air, and it lands knees first into a crouch while the tail whips. The boom folds away.",
   "fx": "The slam gives a flash, two rings, glowing cracks, clods and dust. In the air the boom sprays two venom curtains down onto the ground. The trail is a wet puddle with raindrop ripples and bubbles under a drifting fog bank. Raptors leave ripples as they step through it.",
   "game": "In-game camera, 70 studs behind, at the stop"},
 ]}

BLAST = {
 "id": "blast", "c": "#5cffbe", "name": "Antidote Blast", "was": "Antivenom Pump", "slot": "button · defense",
 "does": "Works while stunned. 0.62 s after the press, the jolt: heal 20 and clear all debuffs for the Dilo and every squadmate within 25 studs, and a shockwave throws enemies within 14 studs back 16 studs and dazes them 0.5 s. Cooldown 18 s.",
 "nowtxt": "the Back Pump on the back",
 "opts": [
  {"l": "A", "name": "Bloom Vent", "where": "back",
   "design": "A turbine vent on a strapped saddle on the back, with a 6-blade rotor inside and four armoured petals folded shut over it like a pod. Two glass antidote tanks on the flanks feed it through hoses; their fluid drains on the jolt and refills over the cooldown.",
   "anim": "Stunned and swaying, the Dilo presses: the petals pop their latches and bloom open while the rotor spins up and the tanks drain. It gathers low, knees loaded and nose down, then on the jolt the petals slam open and it rears back with its head thrown up in a roar, arms flung out and tail whipping. The knees reload, it settles, and the petals close.",
   "fx": "Streaks are sucked into the vent and rings shrink into it, with a 14-stud ring on the ground as the warning. The jolt fires a flash and a mint geyser up out of the vent, and two antidote smoke rings roll out across 25 studs with a mint heal ring on the ground. A white pressure wall throws the raptor 16 studs, tumbling and dazed. The Dilo and the poisoned Pachy squadmate get a mint flash, a heal column, +20 and CLEANSED. Steam drifts from the vent after.",
   "game": "In-game camera, 70 studs behind, the jolt"},
  {"l": "B", "rec": True, "name": "Thumper Greaves", "where": "legs",
   "design": "Slate greaves on both shins with silver knee domes, a pile-driver ram behind each shin that drives a steel stake 2 studs into the ground, and a glass antidote cartridge on the outside of each greave that slides in to inject, drains, then ejects.",
   "anim": "Stunned and swaying, the Dilo shifts its weight onto the left leg as the cartridges clunk in. The rams cock and vent steam and the right knee hauls up high while the body rears back, arms up and tail lifted as a counterweight. Then the foot slams down in 2 frames: the stakes punch in, the knees take a big load, the body pitches forward, the head whips down and the tail slams. It settles, the rams pull back venting steam, and the cartridges eject.",
   "fx": "Mint coils spin round the raised foot over a glowing ring, with the 14-stud warning ring. The stomp cracks the ground with mint seams that spread out and leaves a crater. The enemy side is white and low: a shock wall, two dust rings and flying debris throw the raptor 16 studs. The team side is mint and comes up out of the ground: a 25-stud heal ring and antidote mist welling up through the cracks, then +20 and CLEANSED on the Dilo and the Pachy.",
   "game": "In-game camera, 70 studs behind, the jolt"},
  {"l": "C", "name": "Defib Paddles", "where": "back + arms",
   "design": "A capacitor pack on the back (three silver cans and a pair of crackling spark horns), thick cables over the shoulders, and a big defib paddle on each forearm that stows back along the arm and flips out to the front.",
   "anim": "Stunned and swaying, the paddles flip out with sparks and the arms haul wide while the body leans back and trembles with charge. Then it claps the paddles together in front of its chest and the plates meet dead centre: the body pitches forward and shudders from head to tail, jaw open. It settles and the paddles fold away.",
   "fx": "An arc climbs the horns and another spans the two paddles while it charges. The clap gives a double flash and arcs burst out and into the ground. A mint dome grows out to 25 studs and a heal arc jumps from the paddles to the Pachy squadmate, while a white zap and shock wall throw the raptor 16 studs. +20 and CLEANSED on both healed dinos, and the horns crackle on after.",
   "game": "In-game camera, 70 studs behind, the jolt"},
 ]}

PARTS = [p for p in (NOVA, BLAST, WAKE) if p]
