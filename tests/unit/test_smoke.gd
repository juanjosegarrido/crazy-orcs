extends GutTest
## Test trivial para comprobar que GUT arranca en headless.


func test_suma_basica() -> void:
	var resultado: int = 1 + 1
	assert_eq(resultado, 2, "1 + 1 debería ser 2")
