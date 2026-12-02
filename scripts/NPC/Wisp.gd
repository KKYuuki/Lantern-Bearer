extends "res://scripts/NPC/NPC.gd"

@export var handoff_target_path: NodePath = NodePath("")
@export var detection_radius: float = 250.0
@export_enum("forest", "village") var appearance: String = "forest"
@export_multiline var override_dialogue: String = ""

var _handoff_target: Node = null
var _handed_off: bool = false
var _blocker_shape: CollisionShape2D = null

@export_multiline var dialogue_stage_1: String = "Oh! You can see me?

That's a relief.

I was beginning to think I was talking to myself again.

Wait...

That lantern.

Where did you get it?

No, never mind. I suppose that's not important.

Something about it feels familiar.

I don't remember much.

I don't remember where I came from, or why I'm here.

But I have a feeling we're supposed to go somewhere.

Would you mind if I came along?

I promise I'll try not to get in the way."

@export_multiline var dialogue_stage_2: String = "This place...

I think I've seen it before.

Not exactly as it is now, though.

There used to be more light here.

Edrin, was it?

I remember that name.

I can't remember his face, but I remember the feeling of being safe whenever he was nearby.

Strange, isn't it?

To remember how someone made you feel without remembering who they were.

Do you think the village can return to how it was?

I don't know why, but I really want it to."

@export_multiline var dialogue_stage_3: String = "I remember that sound.

A hammer against metal.

I used to hear it all the time.

Kellan...

He made things for everyone, didn't he?

I remember a workshop filled with warmth.

Someone working late into the night, refusing to stop until everything was fixed.

I wonder if he ever knew how much people depended on him.

I've been thinking about something.

Why would anyone want to take these memories?

They're just ordinary people.

Ordinary lives.

Unless...

Unless that's exactly what makes them important."

@export_multiline var dialogue_stage_4: String = "Mira...

I remember her kindness.

She always seemed to know when someone needed help, even before they asked.

I think I'm beginning to understand the village.

It wasn't the buildings. It wasn't the land.

It was everyone who lived here.

They remembered one another. They cared for one another.

And somehow, that meant something.

Traveler...

Have you ever felt like you've met someone before, even when you know you haven't?

Because sometimes, when I look at you, I feel that way.

It's almost like I've been waiting for you.

I don't know why."

@export_multiline var dialogue_stage_5: String = "Sella...

She remembers the stories.

All of them.

I think I know why that matters now.

The village was never meant to protect a treasure.

It was meant to protect the memories of its people.

The First Lantern preserved them. Every name, every story, every life that had ever gathered beneath its light.

The villagers were its keepers.

And I...

I was supposed to protect the lantern itself.

I remember now.

The Hollow came for the light.

It couldn't take everything while the villagers still remembered one another.

So it made them forget.

And when the memories began to disappear, I tried to hold on to what remained.

I thought I could save everyone.

I was wrong.

There's something else.

I remember someone standing beside me.

Someone who refused to leave.

I can almost hear their voice.

I think...

I think it was you."

@export_multiline var dialogue_stage_6: String = "I remember.

I remember everything.

The First Lantern...

The village...

The people who entrusted their memories to its light.

I was its guardian. I watched over the memories of everyone who called that place home.

But when the Hollow came, I couldn't protect them all.

I tried to hold their memories within myself.

And I lost everything.

But you...

You stayed.

Even when I had forgotten who I was, you kept moving forward.

You brought back the memories of the people I had failed to protect.

You gave them their lives back.

And somehow, you gave me mine.

I remember our promise now.

You told me that even if the world forgot us, we should never forget one another.

I held on to that promise for so long.

I just didn't remember who I had made it with.

I was afraid that remembering everything would mean remembering the end.

But it wasn't the end, was it?

The village is still here.

Its people are still here.

And the light...

The light is still burning.

Thank you, traveler.

No.

Thank you, my old friend.

I think it's time we went home."

@export_multiline var village_dialogue_stage_1: String = "You made it.

I was starting to think the forest would keep you.

This is the village I kept telling you about.

I don't remember much about it myself, but I know one thing — the people here matter.

More than they probably realize.

Something has been hurting them. Making them forget.

Forget their homes, their work, the faces of the ones they love.

I don't know why the village is being tormented.

But I have a feeling the answer is hidden in what they've forgotten.

Talk to them. Listen to what they say.

Maybe together we can figure out what this place really is."

@export_multiline var village_dialogue_stage_2: String = "Edrin...

I remember him now. Not his face — but the way he carried himself.

Like he was responsible for everyone who crossed his path.

He was always watching the tree line. Waiting for someone to come home.

I used to wonder why he cared so much about strangers.

Now I think I understand.

This village was never about walls or wealth.

It was about people looking out for one another.

Edrin was one of the ones who never stopped.

Do you think the others feel it too? That pull to protect the people around them?

Even when they can't remember why?"

@export_multiline var village_dialogue_stage_3: String = "Kellan's forge...

I can almost hear the hammer.

He fixed everything, didn't he? Doors, tools, lanterns...

The ordinary things that keep a village running.

Nobody ever thanked him for it, I bet.

But everyone depended on him.

That's what I keep noticing about this place.

The people who matter most are the ones doing the quiet work.

The ones who remember the little things.

The ones who keep the lights burning.

I wonder if that's why the Hollow came here.

Not for gold. Not for land.

For the memories those quiet people were guarding."

@export_multiline var village_dialogue_stage_4: String = "Mira...

She always knew when someone was hurting.

Before they said a word, she could tell.

That's a rare gift.

To see people the way she did — not as strangers, but as someone worth caring for.

I think that's what this village was built on.

Not power. Not glory.

Just people who refused to let one another suffer alone.

The Hollow wants to take that away.

Make them forget they ever cared.

Make them strangers in their own homes.

But Mira's memory came back to her.

And yours is coming back too.

Maybe that's how we fight it — one memory at a time."

@export_multiline var village_dialogue_stage_5: String = "Sella keeps the stories.

Every name, every birthday, every small kindness.

She writes them all down so nobody is ever truly forgotten.

Did you know that's what the First Lantern is?

Not a treasure. Not a relic.

A promise.

That the memories of ordinary people are worth protecting.

The villagers were its keepers — they just forgot what they were keeping.

The Hollow knows what the lantern holds.

That's why it's making them forget.

If everyone forgets, the light has nothing left to protect.

But Sella still remembers the stories.

And you... you're starting to remember too.

I think we're closer than you realize."


func _ready() -> void:
	super._ready()
	_blocker_shape = get_node_or_null("Blocker/CollisionShape2D") as CollisionShape2D
	if _blocker_shape != null:
		_blocker_shape.disabled = not visible
	if handoff_target_path != NodePath(""):
		_handoff_target = get_node_or_null(handoff_target_path)
		if _handoff_target == null:
			push_error("%s: handoff target not found at %s" % [npc_name, handoff_target_path])
	set_process(_handoff_target != null)


func _process(_delta: float) -> void:
	if _handed_off:
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	if global_position.distance_to(player.global_position) > detection_radius:
		_perform_handoff()


func _perform_handoff() -> void:
	_handed_off = true
	set_process(false)
	monitoring = false
	visible = false
	if _blocker_shape != null:
		_blocker_shape.disabled = true
	_handoff_target.monitoring = true
	_handoff_target.visible = true
	var target_blocker := _handoff_target.get_node_or_null("Blocker/CollisionShape2D") as CollisionShape2D
	if target_blocker != null:
		target_blocker.disabled = false


func _get_dialogue_source() -> String:
	if override_dialogue != "":
		return override_dialogue
	var stage := _current_stage()
	if appearance == "village" and stage < 6:
		match stage:
			5:
				return village_dialogue_stage_5
			4:
				return village_dialogue_stage_4
			3:
				return village_dialogue_stage_3
			2:
				return village_dialogue_stage_2
			_:
				return village_dialogue_stage_1
	match stage:
		6:
			return dialogue_stage_6
		5:
			return dialogue_stage_5
		4:
			return dialogue_stage_4
		3:
			return dialogue_stage_3
		2:
			return dialogue_stage_2
		_:
			return dialogue_stage_1


func _current_stage() -> int:
	if GameManager.has_memory("wisp_memory"):
		return 6
	if GameManager.has_memory("merchant_memory"):
		return 5
	if GameManager.has_memory("healer_memory"):
		return 4
	if GameManager.has_memory("blacksmith_memory"):
		return 3
	if GameManager.has_memory("elder_memory"):
		return 2
	return 1
