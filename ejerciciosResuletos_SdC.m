% =========================================================================
% ANÁLISIS EN FRECUENCIA Y DISEÑO DE COMPENSADORES
% =========================================================================

% Limpieza del entorno de trabajo
clc; clearvars; close all;

% Definición global de la variable compleja de Laplace
s = tf('s');

%% [ EJERCICIO 1: ESTABILIDAD EN LAZO ABIERTO ] ===========================
fprintf('>>> EJERCICIO 1: ANÁLISIS DE ESTABILIDAD\n');

% Planta del sistema
sys1_ol = 20 / (s * (s+2) * (s+5));

% Bode
fig1 = figure('Name', 'Bode - Ej 1');
margin(sys1_ol); grid minor;
exportgraphics(fig1, 'img_01_ej1_bode_planta.png', 'Resolution', 300);

[Gm_1, Pm_1, Wcg_1, Wcp_1] = margin(sys1_ol);
fprintf('Margen de Fase (PM)     : %.2f grados\n', Pm_1);
fprintf('Margen de Ganancia (GM) : %.2f dB\n', 20*log10(Gm_1));

% Lazo cerrado y escalón
sys1_cl = feedback(sys1_ol, 1);
fig2 = figure('Name', 'Escalón - Ej 1');
step(sys1_cl); grid minor;
exportgraphics(fig2, 'img_02_ej1_escalon.png', 'Resolution', 300);

inf1 = stepinfo(sys1_cl);
fprintf('Sobreimpulso            : %.2f %%\n', inf1.Overshoot);
fprintf('Tiempo de Asentamiento  : %.2f s\n\n', inf1.SettlingTime);

%% [ EJERCICIO 2: COMPENSADOR EN ADELANTO ] ===============================
fprintf('>>> EJERCICIO 2: DISEÑO EN ADELANTO\n');

sys2_planta = 5 / ((s+1)*(s+3));

% Sin compensar
fig3 = figure('Name', 'Bode Orig - Ej 2');
margin(sys2_planta); grid minor;
exportgraphics(fig3, 'img_03_ej2_bode_orig.png', 'Resolution', 300);

fig4 = figure('Name', 'Escalón Orig - Ej 2');
step(feedback(sys2_planta, 1)); grid minor;
exportgraphics(fig4, 'img_04_ej2_escalon_orig.png', 'Resolution', 300);

% Diseño del Compensador 
K_adv = 8.25; zero_adv = 2; pole_adv = 8;
C_adv = K_adv * (s + zero_adv) / (s + pole_adv);
sys2_comp = C_adv * sys2_planta;

% Compensado
fig5 = figure('Name', 'Bode Comp - Ej 2');
margin(sys2_comp); grid minor;
exportgraphics(fig5, 'img_05_ej2_bode_comp.png', 'Resolution', 300);

fig6 = figure('Name', 'Escalón Comp - Ej 2');
step(feedback(sys2_comp, 1)); grid minor;
exportgraphics(fig6, 'img_06_ej2_escalon_comp.png', 'Resolution', 300);

inf2 = stepinfo(feedback(sys2_comp, 1));
fprintf('Tiempo de Asentamiento (Compensado) : %.2f s\n\n', inf2.SettlingTime);

%% [ EJERCICIO 3: COMPENSADOR EN RETRASO ] ================================
fprintf('>>> EJERCICIO 3: DISEÑO EN RETRASO\n');

sys3_planta = 10 / (s * (s+4));
Kv_orig = dcgain(s * sys3_planta);

% Sin compensar
fig7 = figure('Name', 'Bode Orig - Ej 3');
margin(sys3_planta); grid minor;
exportgraphics(fig7, 'img_07_ej3_bode_orig.png', 'Resolution', 300);

fig8 = figure('Name', 'Escalón Orig - Ej 3');
step(feedback(sys3_planta, 1)); grid minor;
exportgraphics(fig8, 'img_08_ej3_escalon_orig.png', 'Resolution', 300);

% Diseño del Compensador (Kv x10)
zero_ret = 0.1; pole_ret = 0.01;
C_ret = (s + zero_ret) / (s + pole_ret);
sys3_comp = C_ret * sys3_planta;
Kv_nuevo = dcgain(s * sys3_comp);

% Compensado
fig9 = figure('Name', 'Bode Comp - Ej 3');
margin(sys3_comp); grid minor;
exportgraphics(fig9, 'img_09_ej3_bode_comp.png', 'Resolution', 300);

fig10 = figure('Name', 'Escalón Comp - Ej 3');
step(feedback(sys3_comp, 1)); grid minor;
exportgraphics(fig10, 'img_10_ej3_escalon_comp.png', 'Resolution', 300);

fprintf('Kv Original : %.2f -> Ess = %.3f\n', Kv_orig, 1/Kv_orig);
fprintf('Kv Nuevo    : %.2f -> Ess = %.3f\n\n', Kv_nuevo, 1/Kv_nuevo);

%% [ EJERCICIO 4: COMPENSADOR LEAD-LAG ] ==================================
fprintf('>>> EJERCICIO 4: DISEÑO LEAD-LAG\n');

sys4_planta = 25 / (s * (s+5));

% Original
fig11 = figure('Name', 'Bode Orig - Ej 4');
margin(sys4_planta); grid minor;
exportgraphics(fig11, 'img_11_ej4_bode_orig.png', 'Resolution', 300);

fig12 = figure('Name', 'Escalón Orig - Ej 4');
step(feedback(sys4_planta, 1)); grid minor;
exportgraphics(fig12, 'img_12_ej4_escalon_orig.png', 'Resolution', 300);

% Compensador Total
C_lead = 5 * (s + 1) / (s + 10);
C_lag  = (s + 0.1) / (s + 0.01);
C_total = C_lead * C_lag;

% Intermedio (Solo Lead)
fig13 = figure('Name', 'Bode Solo Lead - Ej 4');
margin(C_lead * sys4_planta); grid minor;
exportgraphics(fig13, 'img_13_ej4_bode_solo_lead.png', 'Resolution', 300);

% Final (Lead-Lag)
sys4_comp = C_total * sys4_planta;
fig14 = figure('Name', 'Bode Lead-Lag - Ej 4');
margin(sys4_comp); grid minor;
exportgraphics(fig14, 'img_14_ej4_bode_leadlag.png', 'Resolution', 300);

fig15 = figure('Name', 'Escalón Lead-Lag - Ej 4');
step(feedback(sys4_comp, 1)); grid minor;
exportgraphics(fig15, 'img_15_ej4_escalon_leadlag.png', 'Resolution', 300);

[~, Pm_4] = margin(sys4_comp);
fprintf('Margen de Fase Final : %.2f grados\n\n', Pm_4);

%% [ EJERCICIO 5: CRITERIO DE NYQUIST ] ===================================
fprintf('>>> EJERCICIO 5: ESTABILIDAD POR NYQUIST\n');

sys5_base = 1 / (s * (s+1) * (s+4));

% Familia de Nyquist
fig16 = figure('Name', 'Nyquist - Ej 5');
nyquist(1*sys5_base, 10*sys5_base, 20*sys5_base);
legend('K=1', 'K=10', 'K=20'); grid on;
exportgraphics(fig16, 'img_16_ej5_nyquist.png', 'Resolution', 300);

% Bode K=10
fig17 = figure('Name', 'Bode K=10 - Ej 5');
margin(10 * sys5_base); grid minor;
exportgraphics(fig17, 'img_17_ej5_bode_k10.png', 'Resolution', 300);

% Escalón K=10
sys5_cl_k10 = feedback(10 * sys5_base, 1);
fig18 = figure('Name', 'Escalón K=10 - Ej 5');
step(sys5_cl_k10); grid minor;
exportgraphics(fig18, 'img_18_ej5_escalon_k10.png', 'Resolution', 300);

fprintf('Polos del sistema en lazo cerrado para K=10:\n');
disp(pole(sys5_cl_k10));

disp('Ejecución finalizada. Las 18 imágenes han sido guardadas secuencialmente.');