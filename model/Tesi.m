% Parameters for the vehicle platooning model (vehicle_platooning.slx).
% This script runs automatically when the model is opened (PreLoadFcn).

L1 = 5;           % truck length [m]
L2 = 7;           % trailer length [m]
M  = 1;           % hitch length [m]
L  = L1+L2+M+5;   % desired distance between vehicles [m] (= 18 m)
C1 = 0.8;         % feedforward weight on the leader (vs. vehicle in front)
K1 = 8;           % gain on the speed difference with the leader
K2 = [2,1];       % PD gains on the distance error with the vehicle in front
