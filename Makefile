SOURCES = menuol tests uitests

.PHONY: lint lint-json format test screenshots unused longs

lint:
	@swiftlint --reporter html > swiftlint.html; open swiftlint.html

lint-json:
	@swiftlint --reporter json > swiftlint.json

format:
	swiftformat $(SOURCES)

test:
	@scripts/test.py

screenshots:
	@scripts/screenshots.py

unused:
	periphery scan

longs:
	@find menuol \( -name '*.swift' \) -type f -print0 \
		| xargs -0 wc -l \
		| sort -rn \
		| head -n 20
