% Script para generar graficas de sistemas de 1er y 2do orden
% y guardarlas automaticamente para el informe LaTeX.
clear; clc; close all;

%% 1. Sistema de Primer Orden: Motor DC (Velocidad)
% Supongamos una ganancia K=1 y constante de tiempo tau=0.5s
K = 1; 
tau_motor = 0.5;
num_motor = [K];
den_motor = [tau_motor 1];
sys_motor = tf(num_motor, den_motor);

figure(1);
step(sys_motor);
title('Respuesta al Escalón: Velocidad Motor DC (1er Orden)');
xlabel('Tiempo (segundos)');
ylabel('Velocidad Angular (rad/s)');
grid on;
% Guardar imagen automáticamente (Resolución 300 dpi ideal para LaTeX)
exportgraphics(gcf, 'fig_motor.png', 'Resolution', 300);

%% 2. Sistema de Primer Orden: Circuito RC
% Supongamos R = 1k Ohm, C = 1000 uF -> tau = 1 segundo
tau_rc = 1;
num_rc = [1];
den_rc = [tau_rc 1];
sys_rc = tf(num_rc, den_rc);

figure(2);
step(sys_rc);
title('Respuesta al Escalón: Voltaje en Capacitor RC (1er Orden)');
xlabel('Tiempo (segundos)');
ylabel('Voltaje (V)');
grid on;
exportgraphics(gcf, 'fig_rc.png', 'Resolution', 300);

%% 3. Sistema de Segundo Orden: Brazo Robótico (Subamortiguado)
% Para que oscile y se vea el sobreimpulso, zeta < 1 (ej. 0.4)
wn_brazo = 5; % Frecuencia natural rad/s
zeta_brazo = 0.4; % Factor de amortiguamiento (subamortiguado)
num_brazo = [wn_brazo^2];
den_brazo = [1, 2*zeta_brazo*wn_brazo, wn_brazo^2];
sys_brazo = tf(num_brazo, den_brazo);

figure(3);
step(sys_brazo);
title('Respuesta al Escalón: Posición Brazo Robótico (Subamortiguado)');
xlabel('Tiempo (segundos)');
ylabel('Posición Angular (grados)');
grid on;
exportgraphics(gcf, 'fig_brazo.png', 'Resolution', 300);

%% 4. Sistema de Segundo Orden: Suspensión (Sobreamortiguado)
% Para que sea lento y sin oscilaciones, zeta > 1 (ej. 1.5)
wn_susp = 10; % Frecuencia natural rad/s
zeta_susp = 1.5; % Factor de amortiguamiento (sobreamortiguado)
num_susp = [wn_susp^2];
den_susp = [1, 2*zeta_susp*wn_susp, wn_susp^2];
sys_susp = tf(num_susp, den_susp);

figure(4);
step(sys_susp);
title('Respuesta al Escalón: Sistema de Suspensión (Sobreamortiguado)');
xlabel('Tiempo (segundos)');
ylabel('Desplazamiento (metros)');
grid on;
exportgraphics(gcf, 'fig_suspension.png', 'Resolution', 300);

disp('¡Todas las imágenes se han generado y guardado exitosamente!');