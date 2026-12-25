% Limpiar memoria y consola
clear all; clc;

% 1. Definicion de Planta y Controlador
s = tf('s');
G = 1 / (s * (s + 1) * (s + 5));

Kp = 18;
Ti = 1.405;
Td = 0.351;
Gc = Kp * (1 + 1/(Ti*s) + Td*s);

L = G * Gc;

% 2. Sistemas Lazo Cerrado
Sys_G_cerrado = feedback(G, 1);
Sys_L_cerrado = feedback(L, 1);

% =========================================================
% GRAFICA 1: Lazo Cerrado (Comparacion)
% =========================================================
fig1 = figure('Name', 'Analisis Lazo Cerrado', 'Color', [0.96 0.96 0.96]);

[y_G_c, t_G_c] = step(Sys_G_cerrado, 35);
[y_L_c, t_L_c] = step(Sys_L_cerrado, 35);

plot(t_G_c, y_G_c, 'k--', 'LineWidth', 1.8); hold on; 
plot(t_L_c, y_L_c, 'm', 'LineWidth', 1.8); hold off;

title('Respuesta Lazo Cerrado: Planta vs. Planta + PID');
xlabel('Tiempo [seg]'); 
ylabel('Respuesta en Amplitud');
legend('Planta sin control', 'Sistema con PID', 'Location', 'best');
grid on;

% Guardar la imagen automaticamente
saveas(fig1, 'Grafica1_Lazo_Cerrado.png');

% =========================================================
% GRAFICA 2: Lazo Abierto (Comparacion hasta 4 millones)
% =========================================================
fig2 = figure('Name', 'Analisis Lazo Abierto', 'Color', [0.96 0.96 0.96]);

[y_G_a, t_G_a] = step(G, 9000);
[y_L_a, t_L_a] = step(L, 9000);

plot(t_G_a, y_G_a, 'k--', 'LineWidth', 1.8); hold on;
plot(t_L_a, y_L_a, 'm', 'LineWidth', 1.8); hold off;

title('Efecto Integral en Lazo Abierto');
xlabel('Tiempo [seg]'); 
ylabel('Respuesta en Amplitud');
legend('G(s) original', 'G(s)*Gc(s) (Doble integrador)', 'Location', 'northwest');
ylim([0, 4e6]); 
grid on;

% Guardar la imagen automaticamente
saveas(fig2, 'Grafica2_Lazo_Abierto.png');

% =========================================================
% GRAFICA 3: Planta original G(s) sola (La Diagonal)
% =========================================================
fig3 = figure('Name', 'G(s) Lazo Abierto', 'Color', [0.96 0.96 0.96]);

plot(t_G_a, y_G_a, 'Color', [0.13 0.55 0.13], 'LineWidth', 2, 'LineStyle', '-.');

title('Respuesta Libre de la Planta G(s) al Escalon');
xlabel('Tiempo [seg]'); 
ylabel('Respuesta en Amplitud');
grid on; 
grid minor; 

% Guardar la imagen automaticamente
saveas(fig3, 'Grafica3_Planta_Diagonal.png');