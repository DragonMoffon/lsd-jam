@tool
extends EditorScript

const OUTPUT = "res://assets/images/bayer/{size}x{size}.png"

func to_binary(intValue: int, size: int) -> String:
	var bin_str: String = ""
	while intValue > 0:
		bin_str = str(intValue & 1) + bin_str
		intValue = intValue >> 1
	while bin_str.length() < size:
		bin_str = "0" + bin_str
	return bin_str

func _interleave(a: int, b: int, n: int) -> int:
	var z: int = 0
	for i in n:
		z |= ((a & (1 << i)) << i) | ((b & (1 << i)) << (i + 1))
	return z
	
func _reverse(a: int, n: int) -> int:
	var z: int = 0
	for i in n:
		z |= ((a >> i) & 1) << (n - i - 1)
	return z

func generate_matrix(n: int) -> Array[int]:
	var size: int = 1<<n
	var area: int = size<<n
	var matrix: Array[int] = []
	matrix.resize(area)
	for x in size:
		for y in size:
			var idx = x * size + y
			matrix[idx] = _reverse(_interleave(x ^ y, x, n), 2*n)
	
	var max_val = matrix.max()
	for x in size:
		for y in size:
			var idx = x * size + y
			var norm = (matrix[idx] - 0.5 * max_val) / float(area) # get actual value used in dithering
			matrix[idx] = int((norm * 0.5 + 0.5) * 255) # convet to 0 - 255 range
	return matrix
	
func create_image(matrix: Array[int], n: int):
	var size: int = 2**n
	var image := Image.new()
	image.set_data(size, size, false, Image.FORMAT_L8, matrix)
	image.save_png(OUTPUT.format({"size": size}))

func _run():
	print()
	for n in 5:
		create_image(generate_matrix(n + 1), n + 1)
