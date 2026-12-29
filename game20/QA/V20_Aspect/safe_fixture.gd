# Test subclass simulates an asymmetric OS display safe area without changing the game.
extends "res://World.gd"
var fixture_safe=Rect2()
func layout_safe_rect():
 if fixture_safe.has_area():return fixture_safe
 return super.layout_safe_rect()
