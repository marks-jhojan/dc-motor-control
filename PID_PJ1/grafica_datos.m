clear; clc; close all;

% 1. Leer el archivo de texto crudo
archivo = 'data.txt';

fileID = fopen(archivo, 'r');
if fileID == -1
    error('No se pudo abrir el archivo data.txt. Asegúrate de que esté en la misma carpeta.');
end

% textscan lee la hora como texto (%s), y luego los dos números (%f,%f)
rawData = textscan(fileID, '%s %f,%f');
fclose(fileID);

% 2. Extraer los vectores de tiempo y velocidad angular
tiempo_ms = rawData{2};
gyroZ_dps = rawData{3};

% 3. Graficar los datos crudos del robot
figure('Name', 'Análisis de Telemetría Real', 'Color', 'w', 'Position', [100, 100, 800, 500]);
plot(tiempo_ms, gyroZ_dps, 'LineWidth', 2, 'Color', '#0072BD');
hold on;

% 4. Agregar el análisis matemático (Líneas de referencia)
v_ss = 1713.45;         % Velocidad de estado estacionario calculada
tau_ms = 145.7;         % Constante de tiempo inercial en ms
v_tau = v_ss * 0.632;   % Velocidad al 63.2% (Definición de Tau)

% Línea de Estado Estacionario (Vss)
yline(v_ss, 'r--', 'LineWidth', 1.5, 'Label', 'Estado Estacionario (1713.45 ^o/s)', ...
    'LabelHorizontalAlignment', 'left', 'FontSize', 12, 'FontWeight', 'bold');

% Marcador y línea de Constante de Tiempo (Tau)
plot(tau_ms, v_tau, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 8);
xline(tau_ms, 'k:', 'LineWidth', 1.5, 'Label', '\tau = 145.7 ms', ...
    'LabelVerticalAlignment', 'bottom', 'FontSize', 11, 'FontWeight', 'bold');
yline(v_tau, 'k:', 'LineWidth', 1.5);

% 5. Decoración académica de la gráfica
title('Curva de Respuesta al Escalón (Telemetría MPU6050)', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Tiempo (milisegundos)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Velocidad Angular Yaw (grados/s)', 'FontSize', 12, 'FontWeight', 'bold');
legend('Respuesta Dinámica del Chasis', 'Location', 'southeast', 'FontSize', 11);
grid on;

% Configuración estética de la cuadrícula
ax = gca;
ax.GridLineStyle = '-.';
ax.GridAlpha = 0.4;

disp('====================================================');
disp(' Análisis de datos telemétricos completado con éxito.');
disp('====================================================');