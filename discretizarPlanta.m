% =========================================================
% PRÁCTICO EXPERIMENTAL: Diseño de Controlador Discreto
% =========================================================
clear; clc; close all;

%% PASO 1: Modelado y Discretización de la Planta
disp('--- Iniciando Paso 1: Discretización ---');
s = tf('s');
G_s = 11.42 / (0.146*s^2 + s); % Planta original en tiempo continuo
Ts = 0.01; % Periodo de muestreo nominal (10 ms)

% Discretización mediante Retenedor de Orden Cero (ZOH)
G_z = c2d(G_s, Ts, 'zoh');
disp('Planta Continua G(s):'); G_s
disp('Planta Discreta G(z):'); G_z

%% PASO 2: Sintonización del Controlador PID Discreto
disp('--- Iniciando Paso 2: Sintonización del PID ---');
C_z = pidtune(G_z, 'PID');
disp('Controlador PID Discreto C(z):'); C_z

%% PASO 3: Diagramas de Bode y Nyquist (Lazo Abierto y Cerrado)
disp('--- Iniciando Paso 3: Análisis en Frecuencia ---');
L_z = C_z * G_z;           % Función de lazo abierto
T_z = feedback(L_z, 1);    % Función de lazo cerrado

% 1. Gráfica de Bode
fig_bode = figure('Name', 'Bode Discreto', 'Color', 'w');
bode(L_z, 'b', T_z, 'r--');
legend('Lazo Abierto L(z)', 'Lazo Cerrado T(z)', 'Location', 'southwest');
grid on;
title('Diagrama de Bode - Sistema Discreto');
% Guardar imagen automáticamente
exportgraphics(fig_bode, '1_bode_discreto.png', 'Resolution', 300);

% 2. Gráfica de Nyquist
fig_nyquist = figure('Name', 'Nyquist Discreto', 'Color', 'w');
nyquist(L_z, 'b', T_z, 'r--');
legend('Lazo Abierto L(z)', 'Lazo Cerrado T(z)');
grid on;
title('Diagrama de Nyquist - Sistema Discreto');
% Guardar imagen automáticamente
exportgraphics(fig_nyquist, '2_nyquist_discreto.png', 'Resolution', 300);

%% PASO 4: Evaluación de Estabilidad y Robustez variando Ts
disp('--- Iniciando Paso 4: Análisis de Robustez ---');
Ts_values = [0.01, 0.05, 0.1];
Kp = 1.75; Ki = 2.13; Kd = 0.163; % Ganancias del PID sintonizado

for i = 1:length(Ts_values)
    Ts_test = Ts_values(i);
    
    % Discretizar la planta y actualizar controlador con el nuevo Ts
    Gz_test = c2d(G_s, Ts_test, 'zoh');
    Cz_test = pid(Kp, Ki, Kd, 'Ts', Ts_test);
    Lz_test = Cz_test * Gz_test;
    
    % Crear una figura independiente para cada prueba
    fig_margin = figure('Name', ['Robustez_Ts_', num2str(Ts_test)], 'Color', 'w');
    margin(Lz_test);
    title(['Margen de Estabilidad con Ts = ', num2str(Ts_test), ' s']);
    
    % Guardar la imagen automáticamente enumerada
    nombre_archivo = ['3_margen_Ts_', num2str(i), '.png'];
    exportgraphics(fig_margin, nombre_archivo, 'Resolution', 300);
end
