# Ontropy

> Pong called. It wants its ball back — but we added black holes, gravity fields, and portals, so good luck with that.

A physics-based iOS pong game built with Objective-C and UIKit. Originally developed as a student project at LMU Munich in 2013.
Trailer: https://www.youtube.com/watch?v=asnsVMe_8rU

![Platform](https://img.shields.io/badge/platform-iOS-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

## Features

- **Gravity Fields** — Bend ball trajectories with placed gravity sources
- **Black Holes** — Capture and redirect balls with singularity physics
- **Ball Cannons** — Launch balls in configurable directions
- **Portals** — Teleport balls between linked entry/exit points
- **Collectables** — Power-ups including paddle resize, multiball, and more
- **Multiball** — Juggle multiple balls simultaneously
- **Curving** — Apply spin to the ball off the paddle
- **40+ Levels** — Progressive difficulty with a star-based achievement system
- **Particle Effects** — CAEmitterLayer-powered visual effects
- **OpenAL Audio** — Spatial sound via OpenAL

## Architecture

```
PhysicalObject          — Base class for all game entities
├── Ball                — Ball physics and velocity
├── Paddle              — Player paddle with scaling
├── Obstacle            — Destructible and solid blocks
├── Portal              — Teleportation pairs
├── Cannon              — Timed ball launchers
├── Collectable         — Power-up items
├── GravityField        — Attraction/repulsion zones
├── Blackhole           — Strong gravity sinks
└── Spawnables          — Base for spawnable objects

Model                   — Game state and object management
ModelSizes              — Screen-adaptive sizing
GameLogic               — Physics, collisions, and scoring
GameView                — Rendering and particle effects
Levels                  — Level definitions and progression
GameFieldViewController — Main game loop and input handling
```

## Building

1. Open `Ontropy.xcodeproj` in Xcode
2. Select an iOS Simulator or device target
3. Build and run (⌘R)

> **Note:** This project was built targeting iOS 5+ with UIKit and does not use Storyboard auto-layout. It is designed for landscape orientation on iPhone.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.