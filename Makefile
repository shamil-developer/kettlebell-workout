.DEFAULT_GOAL := help

.PHONY: help build run
help:
	@printf '%s\n' 'make build  Build the macOS app.' 'make run    Build and open the app.'
build:
	./build.sh
run: build
	/usr/bin/open "dist/Kettlebell Workout.app"
