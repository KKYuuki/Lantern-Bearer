extends "res://scripts/NPC/NPC.gd"

@export_enum("forest", "village") var appearance: String = "forest"
@export_multiline var override_dialogue: String = ""

@export_multiline var dialogue_stage_1: String = "Oh! You can see me? I thought I was talking to myself again.

That lantern... it feels familiar. Where did you get it?

I don't remember where I came from or why I'm here, but I feel we're meant to go somewhere.

Would you mind if I came along? I promise I'll try not to get in the way."

@export_multiline var dialogue_stage_2: String = "This place feels familiar, though it was brighter once.

Edrin... I remember his name, and feeling safe near him?even if I can't remember his face.

Strange, remembering how someone made you feel but not who they were.

Do you think the village can be as it was again? I don't know why, but I hope so."

@export_multiline var dialogue_stage_3: String = "I remember that sound?the hammer against metal. Kellan made things for everyone.

I can picture his warm workshop, him working late until everything was fixed. Did he know how much people depended on him?

Why would anyone take these memories? They're ordinary people, ordinary lives... unless that's what makes them important."

@export_multiline var dialogue_stage_4: String = "Mira... she always knew when someone needed help, even before they asked.

I'm beginning to understand: the village wasn't its buildings or land, but the people who remembered and cared for one another.

Traveler, have you ever felt you'd met someone before? When I look at you, it feels like I've been waiting for you. I don't know why."

@export_multiline var dialogue_stage_5: String = "Sella remembers every story. I see why that matters: the village was meant to protect its people's memories, preserved by the First Lantern. The villagers were its keepers, and I was meant to guard the light.

The Hollow came for the light. While the villagers remembered one another, it couldn't take everything?so it made them forget. I tried to hold on and save them. I was wrong.

I remember someone beside me, refusing to leave. I can almost hear their voice...

I think it was you."

@export_multiline var dialogue_stage_6: String = "I remember everything: the First Lantern, the village, and everyone who entrusted their memories to its light. I was its guardian.

When the Hollow came, I tried to hold their memories inside me, but I couldn't protect them all. I lost everything.

But you stayed. You brought back the memories of those I'd failed?and gave them their lives back. Somehow, you gave me mine.

I remember our promise: even if the world forgot us, we would never forget one another. I held on to it, but forgot who I'd made it with.

I feared remembering meant remembering the end. But it wasn't the end. The village is still here, its people are here, and the light is still burning.

Thank you, traveler. No... thank you, my old friend. It's time we went home."

@export_multiline var village_dialogue_stage_1: String = "You made it?I thought the forest might keep you.

This is the village I told you about. I don't remember much, but I know its people matter.

Something is making them forget their homes, work, and loved ones. The answer may lie in what they've lost.

Talk to them. Maybe together we'll understand what happened."

@export_multiline var village_dialogue_stage_2: String = "Edrin... I remember how he carried responsibility for everyone who crossed his path, always watching the tree line for someone coming home.

I used to wonder why he cared for strangers. Now I understand: this village was about people looking out for one another. Edrin never stopped.

Do the others feel that pull to protect people, even when they can't remember why?"

@export_multiline var village_dialogue_stage_3: String = "Kellan's forge... I can almost hear the hammer. He repaired the things a village needs?doors, tools, lanterns.

No one thanked him, but everyone depended on him. The people who matter most do the quiet work, remember the little things, and keep the lights burning.

Maybe that's why the Hollow came: for the memories they guarded, not gold or land."

@export_multiline var village_dialogue_stage_4: String = "Mira knew when someone was hurting before they said a word. She saw people as worth caring for, not as strangers.

This village was built on people refusing to let one another suffer alone. The Hollow wants them to forget they ever cared, to become strangers in their own homes.

Mira's memory returned, and yours is coming back too. Maybe we fight back one memory at a time."

@export_multiline var village_dialogue_stage_5: String = "Sella keeps the stories?every name, birthday, and small kindness?so no one is forgotten.

Now I understand the First Lantern: a promise that ordinary lives are worth protecting. The villagers were its keepers, though they forgot what they were guarding.

The Hollow knows what the light holds. If everyone forgets, there's nothing left for it to protect.

Sella still remembers, and you're beginning to. We're closer than you think."


func _ready() -> void:
	super._ready()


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
	if GameManager.has_memory("sella_quill_memory"):
		return 5
	if GameManager.has_memory("mira_memory"):
		return 4
	if GameManager.has_memory("kellan_memory"):
		return 3
	if GameManager.has_memory("elder_memory"):
		return 2
	return 1
