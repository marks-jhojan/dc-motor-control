clear; clc; close all;

A = [0 1; 
    0 -5];
B = [0; 
    10];
C = [1 0];
D = 0;

sys_original=ss(A,B,C,D);
polos_originales=eig(A);
disp('Valores de los polos originales');
disp(polos_originales);

%% Análisis de Controlabilidad y Observabilidad

Mc = ctrb(A, B);
rango_Mc = rank(Mc);
if rango_Mc == length(A)
    disp('Sistema controlable.');
else
    disp('Sistema no controlable.');
end

% Matriz de Observabilidad
Mo = obsv(A, C);
rango_Mo = rank(Mo);
if rango_Mo == length(A)
    disp('Sistema observable.');
else
    disp('Sistema no es observable.');
end
disp('---------------------------');
disp(' ');

%% Análisis en Frecuencia (Bode y Nyquist)
% Diagrama de Bode del sistema original
figure(1);
bode(sys_original);
title('Diagrama de Bode - Sistema Original');
grid on;

% Extraer e imprimir los márgenes de estabilidad
[Gm, Pm, Wcg, Wcp] = margin(sys_original);
disp('--- MÁRGENES DE ESTABILIDAD (BODE) ---');
% Si Gm o Pm son infinitos (tipico en 1er/2do orden), MATLAB los trata bien.
fprintf('Margen de Ganancia (Gm): %.2f\n', Gm);
fprintf('Margen de Fase (Pm): %.2f grados\n', Pm);
disp('--------------------------------------');
disp(' ');

% Diagrama de Nyquist del sistema original
figure(2);
nyquist(sys_original);
title('Diagrama de Nyquist - Sistema Original');
grid on;

%% Respuesta al Step
figure(3);
step(sys_original);
title('Sistema Original');
ylabel('Ángulo del motor (\omega)');
grid on;

%% Control
Mp = 0.1;
%zeta = sqrt((log(Mp)^2) / (pi^2 + log(Mp)^2))
zeta = 0.6;
ts = 1.5;
%Wn = 4 / (ts * 0.707)
Wn = 4;

p1 = -zeta*Wn + 1i * Wn * sqrt(1 - zeta^2);
p2 = -zeta*Wn - 1i * Wn * sqrt(1 - zeta^2);
polos_deseados = [p1; p2];

%% Diseño
Kc = place(A, B, polos_deseados);
disp('La matriz de ganancias del controlador [k1 k2] es:');
disp(Kc);

% Sistema en Lazo Cerrado (A_cl = A - B*Kc)
A_cl = A - B*Kc;

% Compensador de prealimentación (Nbar)
Nbar = -inv(C * inv(A_cl) * B);

% Crear el nuevo modelo del sistema controlado
sys_controlado = ss(A_cl, B*Nbar, C, D);

%% Grafica
% Gráfica del sistema controlado
figure(4);
step(sys_controlado);
title('Sistema de control (Lazo Cerrado)');
ylabel('Angulo del motor (\omega)');
grid on;

% Extraer la información de la gráfica para ver si cumplimos
info_respuesta = stepinfo(sys_controlado);
disp('--- RESULTADOS FINALES ---');
fprintf('Tiempo de establecimiento (ts): %.3f segundos (Requisito < 1.5s)\n', info_respuesta.SettlingTime);
fprintf('Sobreimpulso (Overshoot): %.3f %% (Requisito < 10%%)\n', info_respuesta.Overshoot);