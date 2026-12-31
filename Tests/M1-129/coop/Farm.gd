extends Node2D
var pos := Vector2(128,128)
func _process(delta):
	pos += Input.get_vector("ui_left","ui_right","ui_up","ui_down") * 120 * delta
	queue_redraw()

func _draw():
	draw_rect(Rect2(0,0,960,540), Color("99b861"))
	draw_rect(Rect2(pos,Vector2(20,24)), Color("774543"))
