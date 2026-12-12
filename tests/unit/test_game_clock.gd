extends "res://tests/test_case.gd"


func test_full_day_takes_900_seconds():
	var c := GameClock.new()
	var m := c.tick(450.0)
	assert_eq(int(m), 600)
	assert_false(c.is_over())
	c.tick(450.0)
	assert_true(c.is_over())
	assert_eq(c.time_string(), "02:00")


func test_clamps_at_end():
	var c := GameClock.new()
	assert_eq(int(c.tick(5000.0)), 1200)


func test_next_day_and_morning_gap():
	var c := GameClock.new()
	c.tick(900.0)
	assert_eq(int(c.minutes_until_morning()), 240)
	c.start_next_day()
	assert_eq(c.day, 2)
	assert_eq(c.time_string(), "06:00")


func test_daylight_range():
	var c := GameClock.new()
	c.minute_of_day = 780.0  # 13:00
	assert_true(c.daylight() > 0.9)
	c.minute_of_day = 1500.0  # 01:00
	assert_true(c.daylight() < 0.1)
