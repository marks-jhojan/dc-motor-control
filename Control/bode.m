clear; clc; close all;

%Laplace
s = tf('s');

%% Diagrama de bode
% Definición de la planta
P = 8 / (1.5*s + 1);

% Plot bode
figure(1);
margin(P);
title('Diagrama de Bode de la Planta');
grid on;

% Frecuencia de cruce y margen de fase de la planta
[Gm_P, Pm_P, Wcg_P, Wcp_P] = margin(P);
fprintf('--- PARTE B ---\n');
fprintf('Margen de Fase de la planta: %.2f grados\n', Pm_P);
fprintf('Frecuencia de cruce de la planta: %.2f rad/s\n\n', Wcp_P);

%% Diseño del Controlador PI
% Ti = 1.5 para anular el polo
Ti = 0.17; 

% K para obtener una frecuencia de cruce Wc = 5 rad/s
Wc_objetivo = 5;
K = (1.5 * Wc_objetivo) / 8; 

fprintf('--- VALORES Ti y K ---\n');
fprintf('Parametro Ti seleccionado: %.2f s\n', Ti);
fprintf('Ganancia K calculada: %.4f\n\n', K);

% Función de transferencia del controlador
C = K * (1 + 1/(Ti*s));


%% Verificación con diagrama de Bode de la Planta + Controlador
L = C * P; % Lazo abierto

figure(2);
margin(L);
title('Bode del Lazo Abierto con Controlador PI (L(s))');
grid on;

[Gm_L, Pm_L, Wcg_L, Wcp_L] = margin(L);
sys_cl = feedback(L, 1); % Lazo cerrado
bw = bandwidth(sys_cl);  % Calculo del ancho de banda

fprintf('--- Verificación ---\n');
fprintf('Margen de Fase logrado: %.2f grados (Requisito >= 45 grados)\n', Pm_L);
fprintf('Frecuencia de cruce (Wc): %.2f rad/s\n', Wcp_L);
fprintf('Ancho de banda (BW): %.2f rad/s (Requisito >= 5 rad/s)\n\n', bw);

%% Simulación de la respuesta al escalón
figure(3);
step(sys_cl);
title('Respuesta al escalón del sistema en lazo cerrado');
grid on;