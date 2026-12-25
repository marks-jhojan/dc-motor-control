% =========================================================
% Diseño AUTOMÁTICO de Controlador Adelanto-Atraso
% =========================================================
clear; clc; close all;

%% --- 1. PARÁMETROS DE ENTRADA ---
num_G = 11.42;
den_G = [0.146, 1, 0];
s = tf('s');
G = tf(num_G, den_G)

zeta_deseado = 0.6;      
wn_deseada = 15;         
beta_lag = 10;           
z_lag = 0.5;             

%% --- 2. CÁLCULO AUTOMÁTICO - RED DE ADELANTO ---
polos_planta = pole(G);
polo_a_cancelar = abs(min(polos_planta)); 
zc = polo_a_cancelar; 

pc = 2 * zeta_deseado * wn_deseada;

[num, den] = tfdata(G, 'v');
K_planta = num(end) / den(1); 
Kc = (wn_deseada^2) / K_planta;

C_lead = Kc * (s + zc) / (s + pc)

%% --- 3. CÁLCULO AUTOMÁTICO - RED DE ATRASO ---
plag = z_lag / beta_lag;
C_lag = (s + z_lag) / (s + plag)

%% --- 4. CONTROLADOR FINAL Y SISTEMAS EN LAZO CERRADO ---
C = C_lead * C_lag; 

T_unc = feedback(G, 1);       
L_comp = C * G;               
T_comp = feedback(L_comp, 1); 

%% --- 5. VISUALIZACIÓN MÚLTIPLE (COMPARATIVA COMPLETA) ---
figure('Name', 'Análisis Completo: Sin Controlador vs Con Controlador', 'Position', [50, 50, 1200, 700], 'Color', 'w');

% 5.1 Respuesta al Escalón
subplot(2, 2, 1);
step(T_unc, 'r--', T_comp, 'b-', 3);
set(findall(gca,'type','line'),'linewidth',1.5);
legend('Planta Original', 'Sistema Compensado', 'Location', 'southeast');
title('1. Respuesta al Escalón Unitario', 'FontSize', 12);
grid on;

% 5.2 Diagrama de Bode (Comparación Lazo Abierto)
subplot(2, 2, 2);
bode(G, 'r--', L_comp, 'b-');
set(findall(gca,'type','line'),'linewidth',1.5);
legend('Planta Original', 'Sistema Compensado', 'Location', 'southwest');
title('2. Diagrama de Bode', 'FontSize', 12);
grid on;

% 5.3 Diagrama de Nyquist
subplot(2, 2, 3);
nyquist(G, 'r--', L_comp, 'b-');
set(findall(gca,'type','line'),'linewidth',1.5);
legend('Planta Original', 'Sistema Compensado', 'Location', 'northeast');
title('3. Diagrama de Nyquist', 'FontSize', 12);
axis([-3 3 -3 3]); 
grid on;

% 5.4 Mapa de Polos y Ceros (Lazo Cerrado)
subplot(2, 2, 4);
pzmap(T_unc, 'r', T_comp, 'b');
legend('Planta Original', 'Sistema Compensado');
title('4. Mapa de Polos y Ceros (Lazo Cerrado)', 'FontSize', 12);
grid on;

%% --- 6. IMPRESIÓN DE DATOS CALCULADOS EN CONSOLA ---
disp('====================================================');
disp('   RESULTADOS DEL CÁLCULO AUTOMÁTICO DEL CONTROLADOR');
disp('====================================================');
fprintf('  Frecuencia Natural (Wn) : %.2f rad/s\n', wn_deseada);
fprintf('  Amortiguamiento (Zeta)  : %.2f \n', zeta_deseado);
fprintf('----------------------------------------------------\n');
fprintf('[ RED DE ADELANTO ]\n');
fprintf('  -> Cero (Zc) : %.3f (Cancela polo de la planta)\n', zc);
fprintf('  -> Polo (Pc) : %.3f\n', pc);
fprintf('  -> Ganancia (Kc) : %.3f\n', Kc);
fprintf('----------------------------------------------------\n');
fprintf('[ RED DE ATRASO ]\n');
fprintf('  -> Factor (Beta) : %.2f\n', beta_lag);
fprintf('  -> Cero (Zlag)   : %.3f\n', z_lag);
fprintf('  -> Polo (Plag)   : %.3f\n', plag);
disp('====================================================');
disp('   MÉTRICAS SIN CONTROLADOR (LAZO CERRADO)          ');
disp('====================================================');
disp(stepinfo(T_unc));
disp('====================================================');
disp('   MÉTRICAS DEL SISTEMA COMPENSADO (LAZO CERRADO)   ');
disp('====================================================');
disp(stepinfo(T_comp));