% =========================================================================
% EVALUACIÓN DE SISTEMAS EN EL DOMINIO FRECUENCIAL Y TIEMPO
% =========================================================================
close all; clear; clc;

% Declaración explícita de la variable compleja de Laplace
s = tf('s');

%% --- EJERCICIO 1: BODE DE SEGUNDO ORDEN ---
H1 = 25 / (s^2 + 4*s + 25);

figure('Color', 'w', 'Name', 'Bode - Sistema 1');
bode(H1);
grid on;
title('Análisis de Bode - Caso 1');
exportgraphics(gcf, 'Fig1_Bode_Caso1.jpg', 'Resolution', 300);

%% --- EJERCICIO 2: BODE CON POLO EN EL ORIGEN ---
H2 = (9*(s^2 + 0.2*s + 1)) / (s*(s^2 + 1.2*s + 9));

figure('Color', 'w', 'Name', 'Bode - Sistema 2');
bode(H2);
grid on;
title('Análisis de Bode - Caso 2');
exportgraphics(gcf, 'Fig2_Bode_Caso2.jpg', 'Resolution', 300);

%% --- EJERCICIO 3: NYQUIST ESTABLE ---
H3 = 1 / (s^2 + 0.8*s + 1);

figure('Color', 'w', 'Name', 'Nyquist - Sistema 3');
nyquist(H3);
grid on;
title('Plano de Nyquist - Caso 3');
exportgraphics(gcf, 'Fig3_Nyquist_Caso3.jpg', 'Resolution', 300);

%% --- EJERCICIO 4: NYQUIST TIPO 1 ---
H4 = 1 / (s*(s + 1));

figure('Color', 'w', 'Name', 'Nyquist - Sistema 4');
nyquist(H4);
grid on;
title('Plano de Nyquist - Caso 4');
exportgraphics(gcf, 'Fig4_Nyquist_Caso4.jpg', 'Resolution', 300);

%% --- EJERCICIO 5: LUGAR GEOMÉTRICO DE LAS RAÍCES ---
% Tomando constantes de tiempo T1 = 1 y T2 = 2
H5 = 1 / ((s + 1)*(2*s + 1));

figure('Color', 'w', 'Name', 'LGR - Sistema 5');
rlocus(H5);
grid on;
title('Lugar de las Raíces - Caso 5');
exportgraphics(gcf, 'Fig5_LGR_Caso5.jpg', 'Resolution', 300);

%% --- EJERCICIO 6: MÁRGENES DE ESTABILIDAD (K=10 y K=100) ---
% Escenario A: Ganancia K = 10
H6_A = 10 / (s*(s + 1)*(s + 5));
figure('Color', 'w', 'Name', 'Margen - K=10');
margin(H6_A);
grid on;
title('Márgenes de Estabilidad (Ganancia = 10)');
exportgraphics(gcf, 'Fig6A_Margen_10.jpg', 'Resolution', 300);

% Escenario B: Ganancia K = 100
H6_B = 100 / (s*(s + 1)*(s + 5));
figure('Color', 'w', 'Name', 'Margen - K=100');
margin(H6_B);
grid on;
title('Márgenes de Estabilidad (Ganancia = 100)');
exportgraphics(gcf, 'Fig6B_Margen_100.jpg', 'Resolution', 300);

%% --- EJERCICIO 7: BODE Y MÁRGENES (SISTEMA DE ORDEN SUPERIOR) ---
H7 = (20*(s + 1)) / (s*(s + 5)*(s^2 + 2*s + 10));

figure('Color', 'w', 'Name', 'Margen - Sistema 7');
margin(H7);
grid on;
title('Análisis de Márgenes - Caso 7');
exportgraphics(gcf, 'Fig7_Margen_Caso7.jpg', 'Resolution', 300);

% Extracción e impresión de resultados en consola con formato
[Mg, Mf, W_cg, W_cp] = margin(H7);
fprintf('\n=======================================\n');
fprintf('  RESULTADOS DE ESTABILIDAD (CASO 7)\n');
fprintf('=======================================\n');
fprintf('Margen de Ganancia : %.2f dB\n', 20*log10(Mg));
fprintf('Margen de Fase     : %.2f grados\n', Mf);
fprintf('Frec. Cruce Fase   : %.3f rad/s\n', W_cg);
fprintf('Frec. Cruce Ganancia: %.3f rad/s\n', W_cp);
fprintf('=======================================\n');
fprintf('Proceso completado. Gráficas exportadas.\n');