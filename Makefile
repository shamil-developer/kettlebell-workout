.DEFAULT_GOAL := help

.PHONY: help build run test
help:
	@printf '%s\n' 'make build  Build the macOS app.' 'make run    Build and open the app.' 'make test   Run frame-sequence, workout storage and playback tests.'
build:
	./build.sh
run: build
	/usr/bin/open "dist/Kettlebell Workout.app"

test:
	mkdir -p .build
	xcrun swiftc -parse-as-library Sources/FrameSequence.swift Tests/FrameSequenceTests.swift -o .build/frame-sequence-tests
	./.build/frame-sequence-tests
	xcrun swiftc -parse-as-library Sources/FrameSequence.swift Sources/Exercise.swift Sources/WorkoutStore.swift Tests/WorkoutStoreTests.swift -o .build/workout-store-tests
	./.build/workout-store-tests
	xcrun swiftc -parse-as-library Sources/WorkoutPlayback.swift Tests/WorkoutPlaybackTests.swift -o .build/workout-playback-tests
	./.build/workout-playback-tests
