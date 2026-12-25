%% ========================================================================
% PLANTILLA MAESTRA DEFINITIVA - 1er y 2do ORDEN
% ========================================================================
clear; clc; close all;

%% ---> SECCIÓN 1: INGRESO DE DATOS (¡SOLO MODIFICA ESTA PARTE!) <---

% 1.1 Ingresa las matrices de tu sistema original (Planta)
% Ejemplo 2do orden: A = [0 1; -2 -3]; B = [0; 1]; C = [1 0];
% Ejemplo 1er orden: A = -2; B = 1; C = 1;
A = [0 1; 0 0]; 
B = [0; 1];      
C = [1 0];
D = 0;

% 1.2 Ingresa los requisitos de diseño del profesor
ts_requerido = 3;   % Tiempo de establecimiento requerido (en segundos)
Mp_porcentaje = 5;  % Sobreimpulso máximo (solo aplica para 2do orden)

%% ========================================================================
% NO MODIFICAR DE AQUÍ EN ADELANTE - CÁLCULOS AUTOMÁTICOS
% ========================================================================

disp('--- INICIANDO ANÁLISIS DEL SISTEMA ---');

% Detectar el orden del sistema
n = size(A, 1);
fprintf('Orden del sistema detectado: %d\n\n', n);

%% ---> SECCIÓN 2: CONTROLABILIDAD Y OBSERVABILIDAD
% Controlabilidad
Matriz_C = ctrb(A, B);
if rank(Matriz_C) == n
    disp('[OK] El sistema es CONTROLABLE.');
else
    error('ERROR: El sistema NO es controlable.');
end

% Observabilidad
Matriz_O = obsv(A, C);
if rank(Matriz_O) == n
    disp('[OK] El sistema es OBSERVABLE.');
else
    disp('[ADVERTENCIA]: El sistema NO es completamente observable.');
end

%% ---> SECCIÓN 3: CÁLCULO DE POLOS SEGÚN EL ORDEN
disp(' ');
if n == 1
    disp('--- CÁLCULOS PARA SISTEMA DE 1er ORDEN ---');
    % Para 1er orden, ts = 4/a. El polo se ubica en -a.
    a_req = 4 / ts_requerido;
    polos_deseados = -a_req;
    
    fprintf('Polo deseado calculado: %.4f\n', polos_deseados);

elseif n == 2
    disp('--- CÁLCULOS PARA SISTEMA DE 2do ORDEN ---');
    Mp = Mp_porcentaje / 100;
    
    % Fórmulas de 2do orden
    zeta = sqrt((log(Mp)^2) / (pi^2 + log(Mp)^2));
    Wn = 4 / (zeta * ts_requerido);
    
    fprintf('Zeta (Amortiguamiento) = %.4f\n', zeta);
    fprintf('Wn (Frecuencia natural) = %.4f rad/s\n', Wn);
    
    % s = -zeta*Wn +/- j*Wn*sqrt(1 - zeta^2)
    p_real = -zeta * Wn;
    p_imag = Wn * sqrt(1 - zeta^2);
    
    polos_deseados = [p_real + 1i*p_imag; p_real - 1i*p_imag];
    
    disp('Polos deseados calculados:');
    disp(polos_deseados);
else
    error('Esta plantilla está configurada solo para sistemas de 1er y 2do orden.');
end

%% ---> SECCIÓN 4: DISEÑO DEL CONTROLADOR
disp(' ');
% Calcular ganancias K
K = place(A, B, polos_deseados);
disp('Matriz de Ganancias del Controlador (K):');
disp(K);

% Matriz Lazo Cerrado
A_cl = A - B*K;

% Compensador para Error en Estado Estacionario nulo
Nbar = -inv(C * inv(A_cl) * B);
fprintf('Ganancia de prealimentación (Nbar) = %.4f\n', Nbar);

%% ---> SECCIÓN 5: SIMULACIÓN Y VERIFICACIÓN
sys_controlado = ss(A_cl, B*Nbar, C, D);
info = stepinfo(sys_controlado);

disp(' ');
disp('--- RESULTADOS DE LA SIMULACIÓN ---');
fprintf('Tiempo de establecimiento real (ts): %.4f s\n', info.SettlingTime);

if n == 2
    fprintf('Sobreimpulso real (Mp): %.4f %%\n', info.Overshoot);
end

% Gráfica
figure;
step(sys_controlado);
title(sprintf('Respuesta del Sistema (Orden %d)', n));
xlabel('Tiempo (s)');
ylabel('Amplitud');
grid on;