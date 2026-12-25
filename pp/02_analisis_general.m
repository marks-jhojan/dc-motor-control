%% 02_analisis_general.m
% PLANTILLA GENERAL DE ANALISIS DE UN SISTEMA DE CONTROL
%
% Requiere una planta G en el espacio de trabajo o guardada en
% planta_actual.mat por 01_obtener_funcion_transferencia.m.
%
% Analiza:
%   - polos, ceros y ganancia DC
%   - estabilidad en lazo abierto
%   - respuesta al escalon en lazo abierto
%   - lazo cerrado con realimentacion negativa
%   - respuesta temporal y error de estado estable
%   - mapa de polos y ceros
%   - lugar de las raices
%   - Bode y margenes de estabilidad
%
% Pensada principalmente para plantas continuas SISO.

clc;
close all;

%% ========================= CARGAR LA PLANTA ============================
if ~exist('G', 'var')
    if isfile('planta_actual.mat')
        datos = load('planta_actual.mat', 'G');
        G = datos.G;
    else
        error(['No se encontro la planta G. Ejecute primero ', ...
               '01_obtener_funcion_transferencia.m']);
    end
end

G = minreal(G);

fprintf('\n============================================================\n');
fprintf('PLANTA ANALIZADA G(s)\n');
fprintf('============================================================\n');
G

%% ==================== CONFIGURACION DEL ANALISIS =======================
% H = 1 corresponde a realimentacion unitaria.
H = 1;

% Deje t = [] para que MATLAB seleccione el intervalo.
% Ejemplo manual: t = 0:0.001:2;
t = [];

% Criterio del 2 % para el tiempo de asentamiento.
tolerancia_asentamiento = 0.02;

%% ======================== LAZO ABIERTO ================================
polos_G = pole(G);
ceros_G = zero(G);
ganancia_dc_G = dcgain(G);
estable_G = isstable(G);

fprintf('\n--------------------- LAZO ABIERTO -------------------------\n');
fprintf('Polos de G(s):\n');
disp(polos_G);

fprintf('Ceros de G(s):\n');
disp(ceros_G);

fprintf('Ganancia DC de G(s):\n');
disp(ganancia_dc_G);

if estable_G
    fprintf('Conclusion: la planta es estable en lazo abierto.\n');
else
    fprintf('Conclusion: la planta NO es estable en lazo abierto.\n');
end

figure('Name', 'Polos y ceros de la planta');
pzmap(G);
grid on;
title('Mapa de polos y ceros de G(s)');

figure('Name', 'Escalon en lazo abierto');
if isempty(t)
    step(G);
else
    step(G, t);
end
grid on;
title('Respuesta al escalon en lazo abierto');

try
    info_abierto = stepinfo(G, ...
        'SettlingTimeThreshold', tolerancia_asentamiento);

    fprintf('\nIndicadores temporales en lazo abierto:\n');
    disp(info_abierto);
catch ME
    warning('No fue posible calcular stepinfo en lazo abierto: %s', ...
            ME.message);
    info_abierto = [];
end

%% ======================== LAZO CERRADO ================================
% Realimentacion negativa: T = G/(1 + G*H).
T = minreal(feedback(G, H));

fprintf('\n--------------------- LAZO CERRADO -------------------------\n');
fprintf('Funcion de transferencia T(s):\n');
T

polos_T = pole(T);
ceros_T = zero(T);
ganancia_dc_T = dcgain(T);
estable_T = isstable(T);

fprintf('Polos de T(s):\n');
disp(polos_T);

fprintf('Ceros de T(s):\n');
disp(ceros_T);

fprintf('Ganancia DC de T(s):\n');
disp(ganancia_dc_T);

if estable_T
    fprintf('Conclusion: el sistema es estable en lazo cerrado.\n');
else
    fprintf('Conclusion: el sistema NO es estable en lazo cerrado.\n');
end

figure('Name', 'Polos y ceros en lazo cerrado');
pzmap(T);
grid on;
title('Mapa de polos y ceros de T(s)');

figure('Name', 'Escalon en lazo cerrado');
if isempty(t)
    step(T);
else
    step(T, t);
end
grid on;
title('Respuesta al escalon en lazo cerrado');

try
    info_cerrado = stepinfo(T, ...
        'SettlingTimeThreshold', tolerancia_asentamiento);

    fprintf('\nIndicadores temporales en lazo cerrado:\n');
    disp(info_cerrado);

    fprintf('Tiempo de subida: %.6g s\n', info_cerrado.RiseTime);
    fprintf('Tiempo de asentamiento: %.6g s\n', ...
            info_cerrado.SettlingTime);
    fprintf('Sobrepaso: %.6g %%\n', info_cerrado.Overshoot);
    fprintf('Valor pico: %.6g\n', info_cerrado.Peak);
    fprintf('Tiempo al pico: %.6g s\n', info_cerrado.PeakTime);
catch ME
    warning('No fue posible calcular stepinfo en lazo cerrado: %s', ...
            ME.message);
    info_cerrado = [];
end

%% =============== ERROR DE ESTADO ESTABLE PARA ESCALON ================
% Para escalon unitario: Ess = |1 - valor final|.
if estable_T && isfinite(ganancia_dc_T)
    error_estado_estable = abs(1 - ganancia_dc_T);
    fprintf('\nError de estado estable ante escalon unitario:\n');
    fprintf('Ess = %.6g\n', error_estado_estable);
else
    error_estado_estable = NaN;
    fprintf(['\nNo se calcula Ess con dcgain porque el sistema no es ', ...
             'estable o su ganancia DC no es finita.\n']);
end

%% ================= HERRAMIENTAS GRAFICAS ADICIONALES ==================
figure('Name', 'Lugar de las raices');
rlocus(G);
grid on;
title('Lugar de las raices de G(s)');

figure('Name', 'Diagrama de Bode');
bode(G);
grid on;
title('Diagrama de Bode de G(s)');

figure('Name', 'Margenes de estabilidad');
margin(G);
grid on;
title('Margenes de ganancia y fase de G(s)');

try
    [Gm, Pm, Wcg, Wcp] = margin(G);

    fprintf('\n---------------- MARGENES DE ESTABILIDAD ------------------\n');
    fprintf('Margen de ganancia Gm: %.6g\n', Gm);
    fprintf('Margen de fase Pm: %.6g grados\n', Pm);
    fprintf('Frecuencia de cruce de fase Wcg: %.6g rad/s\n', Wcg);
    fprintf('Frecuencia de cruce de ganancia Wcp: %.6g rad/s\n', Wcp);
catch ME
    warning('No fue posible calcular los margenes: %s', ME.message);
end

%% ======================= RESUMEN AUTOMATICO ===========================
fprintf('\n============================================================\n');
fprintf('RESUMEN\n');
fprintf('============================================================\n');
fprintf('Orden de la planta: %d\n', order(G));
fprintf('Estable en lazo abierto: %s\n', local_si_no(estable_G));
fprintf('Estable en lazo cerrado: %s\n', local_si_no(estable_T));

if ~isempty(info_cerrado)
    fprintf('Ts en lazo cerrado: %.6g s\n', ...
            info_cerrado.SettlingTime);
    fprintf('Mp en lazo cerrado: %.6g %%\n', ...
            info_cerrado.Overshoot);
end

if ~isnan(error_estado_estable)
    fprintf('Ess ante escalon: %.6g\n', error_estado_estable);
end

save('analisis_actual.mat', 'G', 'T', 'polos_G', 'ceros_G', ...
     'polos_T', 'ceros_T', 'estable_G', 'estable_T', ...
     'ganancia_dc_G', 'ganancia_dc_T', 'error_estado_estable');

fprintf('\nResultados guardados en analisis_actual.mat\n');
fprintf('Ahora puede ejecutar 03_diseno_controlador.m\n');

%% FUNCION LOCAL
function texto = local_si_no(valor)
    if valor
        texto = 'SI';
    else
        texto = 'NO';
    end
end
