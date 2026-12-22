.DEFAULT_GOAL := help

.PHONY: help build run test
help:
	@printf '%s\n' 'make build  Build the macOS app.' 'make run    Build and open the app.' 'make test   Run the frame-sequence tests.'
build:
	./build.sh
run: build
	/usr/bin/open "dist/Kettlebell Workout.app"

test:
	mkdir -p .build
	xcrun swiftc -parse-as-library Sources/FrameSequence.swift Tests/FrameSequenceTests.swift -o .build/frame-sequence-tests
	./.build/frame-sequence-tests
