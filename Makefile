.DEFAULT_GOAL := help

export DEVELOPER_DIR ?= /Applications/Xcode.app/Contents/Developer
SWIFTC = xcrun swiftc -target "$(shell uname -m)-apple-macos27.0"

.PHONY: help build run test
help:
	@printf '%s\n' 'make build  Build the macOS app.' 'make run    Build and open the app.' 'make test   Run frame-sequence, workout storage and playback tests.'
build:
	./build.sh
run: build
	/usr/bin/open "dist/Kettlebell Workout.app"

test:
	mkdir -p .build
	$(SWIFTC) -parse-as-library Sources/FrameSequence.swift Tests/FrameSequenceTests.swift -o .build/frame-sequence-tests
	./.build/frame-sequence-tests
	$(SWIFTC) -parse-as-library Sources/FrameSequence.swift Sources/Exercise.swift Sources/WorkoutStore.swift Tests/WorkoutStoreTests.swift -o .build/workout-store-tests
	./.build/workout-store-tests
	$(SWIFTC) -parse-as-library Sources/WorkoutPlayback.swift Sources/PlaybackDesign.swift Tests/WorkoutPlaybackTests.swift -o .build/workout-playback-tests
	./.build/workout-playback-tests
