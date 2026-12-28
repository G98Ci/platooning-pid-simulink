# PID Control for Vehicle Platooning

**Bachelor's Thesis in Electronic Engineering** – University of Catania (DIEEI), A.Y. 2024/2025
Supervisor: Prof. Giovanni Muscato

A convoy of one leader and four follower vehicles is modeled in **MATLAB/Simulink**. Each follower is driven by a **PD controller** (feedforward + feedback) that keeps a constant distance from the vehicle in front. The gains are tuned first by hand and then with MATLAB's **PID Tuner**. The controller is then tested under two realistic disturbances: a communication delay and a sudden braking of the leader.

---

## What is platooning?

*Platooning* is an automated driving technique in which several vehicles travel in a column at a short, constant distance. The first vehicle (**leader**) drives, and the others (**followers**) receive position, speed and acceleration from the leader and from the vehicle in front. Each follower uses this information to adjust its own acceleration through a controller.

The main benefits are lower fuel consumption, smoother traffic and higher safety.

## Project goals

Starting from the official MathWorks example [*Design Controller for Vehicle Platooning*](https://www.mathworks.com/help/control/ug/design-controller-for-vehicle-platooning.html), I:

1. rebuilt the model in **Simulink** (1 leader + 4 followers);
2. designed and tuned the followers' **controllers**;
3. tested the system's **robustness** under two realistic disturbances.

## The model

![Simulink model](images/schema_simulink.png)

- Each vehicle is a **first-order system** with time constant τ = 0.5 s. It takes an acceleration as input and integrates it to obtain speed and position.
- The leader follows a **sinusoidal** acceleration profile.
- Each follower has its own subsystem containing its controller.

## The controller

I used a **PD** controller (no integral action). Each follower computes its acceleration as:

$$
a_{fol} = C_1\, a_{lead} + (1 - C_1)\, a_{front} - K_1 (v_{fol} - v_{lead}) - K_2 (x_{fol} - x_{front} + L)
$$

- **Feedforward** (first two terms): the follower "copies" the accelerations of the leader and of the vehicle in front, with a weight C₁ = 0.8 on the leader.
- **Feedback** (last two terms): it corrects the speed difference from the leader (K₁) and the distance error from the vehicle in front (K₂). Here L is the desired distance (18 m: vehicle length plus a 5 m safety gap).

![Control law in Simulink](images/legge_di_controllo.png)

## Gain tuning

1. **Tests with wrong gains**, to understand their effect: gains that are too low make the system slow, while gains that are too high cause oscillations and instability.
2. **Manual tuning**: K₁ = 8, K₂ = [2, 1]. The response is acceptable but can be improved.
3. **MATLAB PID Tuner**: adjusting *Response Time* and *Transient Behavior* gives a faster and more stable response.

**Final result:** after the initial transient, all followers settle at the desired distance and track the leader's speed.

![Results after PID Tuner](images/risultati_pid_tuner.png)
*Left: inter-vehicle distances. Right: speed of the leader and of the 4 followers. Plot labels are in Italian: "distanza" = distance, "velocità" = speed.*

## Robustness tests

| Disturbance | How it was simulated | Result |
|---|---|---|
| **Communication delay** | *Transport Delay* block of 0.5 s on the leader's speed signal | Slightly delayed reaction and slightly longer settling time, but no oscillations |
| **Sudden braking** | Step of –3 m/s² on the leader's acceleration at t = 20 s | The followers brake together with the leader and the distance between vehicles stays stable |

![Leader braking](images/frenata_leader.png)

## Repository structure

```
platooning-pid-simulink/
├── README.md
├── docs/
│   └── tesi_platooning.pdf   ← full thesis (in Italian)
├── images/                   ← plots and diagrams used above
└── model/
    ├── vehicle_platooning.slx  ← Simulink model
    └── Tesi.m                  ← parameters (distance L, gains C1, K1, K2)
```

## How to run

Requirements: MATLAB **R2025a** or newer, with **Simulink** and the **Control System Toolbox**.

1. Set `model/` as the current folder in MATLAB.
2. Open `vehicle_platooning.slx`. The parameters in `Tesi.m` are loaded automatically.
3. Press **Run** (simulation time: 50 s) and check the results in the *Scopes*.

The model as saved includes the **sudden braking** test (Step block at t = 20 s). To see the nominal case, set the Step block's final value to 0. To change the gains, edit `Tesi.m` and reopen the model.

## Future work

- Full PID (with integral action) or model predictive control (**MPC**)
- **Speed-dependent** safety distance instead of a fixed one
- Sensor **noise** and **loss of communication** with the leader
- **Multi-lane** scenarios, with vehicles joining and leaving the platoon

## References

- MathWorks, [*Design Controller for Vehicle Platooning*](https://www.mathworks.com/help/control/ug/design-controller-for-vehicle-platooning.html)
- K. J. Åström, T. Hägglund, *PID Controllers: Theory, Design, and Tuning*, 1995
- S. E. Shladover, *Automated Vehicles for Highway Operations (Platooning)*, IEEE T-ITS, 2000
