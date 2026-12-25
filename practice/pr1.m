clear; clc; close all;

num = [0.1];
den = [0.01 0.14 0.41 0];

G = tf(num,den);

A = [0   1    0;
     0  -10   5;
     0  -0.2 -4];

B = [0;
     0;
     2];

C = [1 0 0];

D = 0;

sys = ss(A,B,C,D);

G_ss = minreal(tf(sys));

pole(G);
zero(G);
isstable(G);

figure;
step(G);
grid on;

figure;
pzmap(G);
grid on;


T0 = feedback(G,1);

pole(T0)
isstable(T0)
stepinfo(T0)
dcgain(T0)

figure;
step(T0);
grid on;

Co = ctrb(A,B);
rangoCo = rank(Co)

Ob = obsv(A,C);
rangoOb = rank(Ob)


