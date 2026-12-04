class_name DriveName
extends RefCounted
## Asteroid number to drive label: 1 = C:\, 2 = D:\ ... 24 = Z:\, 25 = AA:\, 26 = AB:\ ...


static func of(n: int) -> String:
	var i: int = maxi(n, 1) - 1
	if i < 24:
		return "%s:\\" % char(67 + i)
	var j: int = i - 24
	@warning_ignore("integer_division")
	var a: int = (j / 26) % 26
	var b: int = j % 26
	return "%s%s:\\" % [char(65 + a), char(65 + b)]
