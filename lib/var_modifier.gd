class_name VarModifier extends Resource
## It provides a method to modifer a float dynamically in code. This
## could be done using first class functions, but having it use an enum makes working
## in the editor nicer

enum ModificationMethod {Add, Multiply, Set}

func _apply_method(method: ModificationMethod, base: float, modification: float) -> float:
	match method:
		ModificationMethod.Add:
			return base + modification
		ModificationMethod.Multiply:
			return base * modification
		ModificationMethod.Set:
			return modification
	return base
