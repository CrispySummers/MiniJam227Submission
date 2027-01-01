extends Node
enum Seasons
{
	Fall,
	Winter,
	Spring,
	Summer
	}
var CurrentSeason = Seasons.Spring
@onready var SeasonTimer: Timer = $Timer
@export var SeasonChange = false
@export var TimerLength = 3
func _ready() -> void:
	SeasonTimer.start(TimerLength)
func _process(_delta: float)  -> void: 
	if SeasonChange == true:
		CurrentSeason = (CurrentSeason + 1) % 4 as Seasons
		SeasonChange = false
		#Put what the seasons do
		print(CurrentSeason)
		if CurrentSeason == Seasons.Spring:
			pass
		elif CurrentSeason == Seasons.Summer:
			pass
		elif CurrentSeason == Seasons.Fall:
			pass
		elif CurrentSeason == Seasons.Winter:
			pass
func _on_season_timer_timeout() -> void:
	SeasonChange = true
	SeasonTimer.start(TimerLength)
