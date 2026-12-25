clear all; clc; close all;
%% EJEMPLO 2: Control de Velocidad en EE

% Parámetros de la planta
R = 2;       L = 0.5;
Kt = 0.015;  Ke = 0.015;
J = 0.02;    b = 0.02;

% Matrices del sistema en lazo abierto
A = [-b/J,    Kt/J;
     -Ke/L,  -R/L];
B = [0;
     1/L];

C = [1 0];

D = 0;

sys_abierto = ss(A,B,C,D);

% Estabilidad - Autovalores
eig(A)

% Controlabilidad y Observabilidad
rank(ctrb(A,B))
rank(obsv(A, C))

% Respuesta al escalón en lazo abierto
step(sys_abierto);
grid on
title('Lazo abierto: respuesta de \omega ante escalon en v')

%% 1. Cálculo de Polos Deseados según especificaciones
% Parámetros de diseño
zeta = 0.6;           % Para Mp <= 10%
Ts = 1.5;             % Tiempo de asentamiento <= 1.5s
wn = 3.5; % Frecuencia natural

% Cálculo de raíces complejas conjugadas (s1, s2)
sigma = -zeta * wn;
wd = wn * sqrt(1 - zeta^2);

% Agrupamos los polos
J = [sigma+1j*wd, sigma-1j*wd];


%% 2. Diseño del Controlador de Realimentación de Estados
% Cálculo de la matriz de ganancias K
K = place(A, B, J);

disp('Matriz de Ganancias del Controlador (K):');
disp(K);

%% 3. Simulación y verificación del Sistema en Lazo Cerrado
% Las nuevas matrices con realimentación u = -Kx
Acl = A - B*K;

N = -1/(C*(Acl\B));

% Sistema en lazo cerrado sin compensar
sys_cl = ss(Acl, B*N, C, D);
step(sys_cl_raw);
grid on
title('Lazo cerrado: respuesta de \omega ante escalon en v')

% Cálculo de la precompensación (Nbar)
% Ganancia inversa de la ganancia estática (DC) del sistema cerrado
ganancia_dc = dcgain(sys_cl_raw);
Nbar = 1 / ganancia_dc;

% Sistema final: u = Nbar*r - K*x
sys_cl_final = ss(Acl, B_cl*Nbar, C_cl, D_cl);

% Mostramos las métricas de desempeño para verificar
info = stepinfo(sys_cl_final);
disp('Métricas de Desempeño en Lazo Cerrado:');
disp(info);

%% 4. Gráficas
figure;
step(sys_cl_final);
title('Respuesta al Escalón - Control de Velocidad \omega(t)');
xlabel('Tiempo (s)');
ylabel('Velocidad Angular (rad/s)');
grid on;