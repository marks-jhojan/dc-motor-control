% =========================================================
% Análisis de Respuesta en Frecuencia: Bode, Nyquist y Márgenes
% =========================================================
clear; clc; close all;

% ---------------------------------------------------------
% Ejercicio 1: Diagrama de Bode
% G(s) = 25 / (s^2 + 4s + 25)
% ---------------------------------------------------------
num1 = 25;
den1 = [1, 4, 25];
G1 = tf(num1, den1);
fig1 = figure(1);
bode(G1);
grid on;
title('Diagrama de Bode - Ejercicio 1');
saveas(fig1, 'Bode_Ejercicio1.jpg');

% ---------------------------------------------------------
% Ejercicio 2: Diagrama de Bode
% G(s) = 9(s^2 + 0.2s + 1) / (s(s^2 + 1.2s + 9))
% ---------------------------------------------------------
num2 = [9, 1.8, 9];
den2 = [1, 1.2, 9, 0];
G2 = tf(num2, den2);
fig2 = figure(2);
bode(G2);
grid on;
title('Diagrama de Bode - Ejercicio 2');
saveas(fig2, 'Bode_Ejercicio2.jpg');

% ---------------------------------------------------------
% Ejercicio 3: Diagrama de Nyquist
% G(s) = 1 / (s^2 + 0.8s + 1)
% ---------------------------------------------------------
num3 = 1;
den3 = [1, 0.8, 1];
G3 = tf(num3, den3);
fig3 = figure(3);
nyquist(G3);
grid on;
title('Diagrama de Nyquist - Ejercicio 3');
saveas(fig3, 'Nyquist_Ejercicio3.jpg');

% ---------------------------------------------------------
% Ejercicio 4: Diagrama de Nyquist
% G(s) = 1 / (s(s + 1))
% ---------------------------------------------------------
num4 = 1;
den4 = [1, 1, 0];
G4 = tf(num4, den4);
fig4 = figure(4);
nyquist(G4);
grid on;
title('Diagrama de Nyquist - Ejercicio 4');
saveas(fig4, 'Nyquist_Ejercicio4.jpg');

% ---------------------------------------------------------
% Ejercicio 5: Estabilidad de sistema de segundo orden
% G(s)H(s) = K / ((T1*s + 1)*(T2*s + 1))
% Se asumen valores genericos T1 = 1 y T2 = 2 para la demostracion grafica
% ---------------------------------------------------------
T1 = 1;
T2 = 2;
num5 = 1;
den5 = conv([T1 1], [T2 1]);
sys5 = tf(num5, den5);

fig5 = figure(5);
rlocus(sys5);
grid on;
title('Lugar de las Raices - Ejercicio 5');
saveas(fig5, 'Ejercicio5_Estabilidad.jpg');

% ---------------------------------------------------------
% Ejercicio 6: Margenes para K=10 y K=100
% G(s) = K / (s*(s+1)*(s+5))
% ---------------------------------------------------------
den6 = [1 6 5 0];

% Caso A: K = 10
sys6_10 = tf(10, den6);
fig6 = figure(6);
margin(sys6_10);
grid on;
title('Margenes de Fase y Ganancia (K = 10) - Ejercicio 6');
saveas(fig6, 'Ejercicio6_Margen_K10.jpg');

% Caso B: K = 100
sys6_100 = tf(100, den6);
fig7 = figure(7);
margin(sys6_100);
grid on;
title('Margenes de Fase y Ganancia (K = 100) - Ejercicio 6');
saveas(fig7, 'Ejercicio6_Margen_K100.jpg');

% ---------------------------------------------------------
% Ejercicio 7: Bode y margenes del sistema con ceros
% G(s) = 20(s+1) / (s(s+5)(s^2+2s+10))
% ---------------------------------------------------------
num7 = 20 * [1 1];
den7 = conv([1 5 0], [1 2 10]); 
sys7 = tf(num7, den7);

fig8 = figure(8);
margin(sys7);
grid on;
title('Diagrama de Bode y Margenes - Ejercicio 7');
saveas(fig8, 'Ejercicio7_Bode_Margenes.jpg');

% Extraccion de valores exactos
[Gm, Pm, Wcg, Wcp] = margin(sys7);
disp('--- RESULTADOS EJERCICIO 7 ---');
disp(['Margen de Ganancia (dB): ', num2str(20*log10(Gm))]);
disp(['Margen de Fase (grados): ', num2str(Pm)]);
disp(['Frecuencia de cruce de fase (rad/s): ', num2str(Wcg)]);
disp(['Frecuencia de cruce de ganancia (rad/s): ', num2str(Wcp)]);
disp('------------------------------');

disp('Las graficas se generaron y guardaron en formato JPG correctamente.');