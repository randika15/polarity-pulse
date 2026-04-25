# 🌌 Polarity Pulse

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Flame](https://img.shields.io/badge/Flame-Engine-%23F68105.svg?style=for-the-badge&logo=flame&logoColor=white)](https://flame-engine.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)

**Polarity Pulse** is a high-performance, infinite "gravity-faller" built using the **Flutter** framework and the **Flame Engine**. Dive into a neon-soaked world where you don't control the character—you control the physics.

---

## 🕹 The Mechanics

In Polarity Pulse, survival depends on your ability to manipulate the environment in real-time.

*   **Gravity Flip (Tap):** Instantly switch horizontal pull between left and right walls.
*   **Polarity Shift (Double Tap):** Toggle your player's color between **Neon Red** and **Neon Blue**.
*   **The Challenge:** Fall infinitely through procedurally generated gates. Match your player's color to the gate's "Pass-Through" zone or face destruction.

---

## ✨ Key Features

-   **⚡ Vector-Based Physics:** Custom acceleration, damping, and terminal velocity logic for a buttery-smooth gameplay feel.
-   **🎨 Dynamic Environments:** Immersive background themes that transition as you level up and increase your score.
-   **🔄 Procedural Generation:** Never the same run twice. Gates and obstacles are generated on-the-fly with increasing difficulty.
-   **💥 Visual "Juice":** Neon glow effects (MaskFilter blur), screen shake on impact, and smooth parallax scrolling.
-   **🏆 Leveling System:** Multiple difficulty tiers with escalating speed and faster spawn intervals.

---

## 🛠 Tech Stack

-   **Engine:** [Flame 1.11.0+](https://flame-engine.org)
-   **Physics:** Custom Vector2 math for horizontal momentum and gravity.
-   **State Management:** Flame Component Lifecycle + Flutter Overlay system for HUD and Game Over screens.
-   **Rendering:** Canvas-based procedural drawing for lightweight, scalable graphics.

---

## 🚀 Getting Started

### Prerequisites
-   Flutter SDK (Stable channel)
-   An IDE (VS Code, IntelliJ, or Android Studio)

### Installation
1.  **Clone the repository:**
    ```bash
    git clone https://github.com/YOUR_USERNAME/polarity-pulse.git
    ```
2.  **Navigate to the project:**
    ```bash
    cd polarity-pulse
    ```
3.  **Install dependencies:**
    ```bash
    flutter pub get
    ```
4.  **Run the game:**
    ```bash
    flutter run
    ```

---

## 🧠 Core Logic: The "Pulse" Movement

To achieve the smooth arcade feel, the movement uses a damped acceleration model:

```dart
@override
void update(double dt) {
  super.update(dt);

  // 1. Calculate Acceleration based on Gravity side
  double acceleration = isGravityRight ? 2500 : -2500;

  // 2. Apply Velocity with Damping (Friction)
  velocity.x += acceleration * dt;
  velocity.x *= 0.95; 

  // 3. Update Position
  position.x += velocity.x * dt;

  // 4. Screen Clamping
  position.x = position.x.clamp(radius, gameRef.size.x - radius);
}
```

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

<p align="center">
  Built with ❤️ using Flutter & Flame
</p>