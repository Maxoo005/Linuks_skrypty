build:
	docker compose build

shell:
	docker compose run --rm lab

test:
	docker compose run --rm lab bash -c "shellcheck lab*/*.sh testy/*.sh && bash testy/smoke.sh"

.PHONY: build shell test
