% Limpiar entorno y cerrar figuras
clear; clc; close all;

% Definir la variable s
s = tf('s');

disp('Calculando y generando gráficas personalizadas...');

%% Función 1
G1 = (10*(s+2)) / (s^2 * (s+1) * (s+10));
p1 = pole(G1); % Extrae los polos
z1 = zero(G1); % Extrae los ceros

figure(1);
hold on;
% Graficar polos (x grandes) y ceros (o grandes)
plot(real(p1), imag(p1), 'x', 'MarkerSize', 15, 'LineWidth', 3, 'Color', '#D95319'); 
plot(real(z1), imag(z1), 'o', 'MarkerSize', 15, 'LineWidth', 3, 'Color', '#0072BD');
% Configuración visual
xline(0, 'k--'); yline(0, 'k--'); % Líneas de los ejes centrales
grid on;
title('Polos y Ceros Finitos: $$G(s) = \frac{10(s+2)}{s^2(s+1)(s+10)}$$', 'Interpreter', 'latex', 'FontSize', 16);
xlabel('Eje Real'); ylabel('Eje Imaginario');
legend('Polos', 'Ceros', 'Location', 'best');
hold off;
saveas(gcf, 'ejercicio_1_puntos_grandes.png');

%% Función 2
G2 = (10*s*(s+1)) / ((s+2) * (s^2 + 3*s + 2));
p2 = pole(G2);
z2 = zero(G2);

figure(2);
hold on;
plot(real(p2), imag(p2), 'x', 'MarkerSize', 15, 'LineWidth', 3, 'Color', '#D95319');
plot(real(z2), imag(z2), 'o', 'MarkerSize', 15, 'LineWidth', 3, 'Color', '#0072BD');
xline(0, 'k--'); yline(0, 'k--');
grid on;
title('Polos y Ceros Finitos: $$G(s) = \frac{10s(s+1)}{(s+2)(s^2+3s+2)}$$', 'Interpreter', 'latex', 'FontSize', 16);
xlabel('Eje Real'); ylabel('Eje Imaginario');
legend('Polos', 'Ceros', 'Location', 'best');
hold off;
saveas(gcf, 'ejercicio_2_puntos_grandes.png');

%% Función 3
G3 = (10*(s+2)) / (s * (s^2 + 2*s + 2));
p3 = pole(G3);
z3 = zero(G3);

figure(3);
hold on;
plot(real(p3), imag(p3), 'x', 'MarkerSize', 15, 'LineWidth', 3, 'Color', '#D95319');
plot(real(z3), imag(z3), 'o', 'MarkerSize', 15, 'LineWidth', 3, 'Color', '#0072BD');
xline(0, 'k--'); yline(0, 'k--');
grid on;
title('Polos y Ceros Finitos: $$G(s) = \frac{10(s+2)}{s(s^2+2s+2)}$$', 'Interpreter', 'latex', 'FontSize', 16);
xlabel('Eje Real'); ylabel('Eje Imaginario');
legend('Polos', 'Ceros', 'Location', 'best');
hold off;
saveas(gcf, 'ejercicio_3_puntos_grandes.png');

%% Función 4
% Usamos solo la parte racional para calcular los polos y ceros finitos
G4 = 1 / (10*s*(s+1)*(s+2));
p4 = pole(G4);
z4 = zero(G4);

figure(4);
hold on;
plot(real(p4), imag(p4), 'x', 'MarkerSize', 15, 'LineWidth', 3, 'Color', '#D95319');
% Esta función no tiene ceros finitos, pero dejamos el código listo por si acaso
if ~isempty(z4)
    plot(real(z4), imag(z4), 'o', 'MarkerSize', 15, 'LineWidth', 3, 'Color', '#0072BD');
end
xline(0, 'k--'); yline(0, 'k--');
grid on;
title('Polos y Ceros Finitos: $$G(s) = \frac{e^{-2s}}{10s(s+1)(s+2)}$$', 'Interpreter', 'latex', 'FontSize', 16);
xlabel('Eje Real'); ylabel('Eje Imaginario');
% Ajustamos la leyenda dependiendo de si hay ceros o no
if isempty(z4)
    legend('Polos', 'Location', 'best');
else
    legend('Polos', 'Ceros', 'Location', 'best');
end
hold off;
saveas(gcf, 'ejercicio_4_puntos_grandes.png');

disp('¡Gráficas creadas y guardadas con éxito!');