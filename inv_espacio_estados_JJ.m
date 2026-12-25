clear; clc; close all;

%% ============================================================
% CONTROL EN ESPACIO DE ESTADOS
% Sistema Masa-Resorte-Amortiguador
% Estudiante: Jhojan Vicente Jimenez Armijos
%% ============================================================

%% 0. Carpeta de resultados
carpeta_resultados = fullfile(pwd, 'resultados_msa_jhojan');

if ~exist(carpeta_resultados, 'dir')
    mkdir(carpeta_resultados);
end

% Guardar tambien la salida del Command Window
archivo_diary = fullfile(carpeta_resultados, 'resultados_command_window.txt');

if exist(archivo_diary, 'file')
    delete(archivo_diary);
end

diary(archivo_diary);
diary on;

disp('============================================================')
disp('CONTROL EN ESPACIO DE ESTADOS - SISTEMA MSA')
disp('============================================================')
fprintf('Carpeta de resultados: %s\n\n', carpeta_resultados);

%% 1. Parametros fisicos del sistema
m = 1;      % kg
b = 2;      % N*s/m
k = 5;      % N/m

%% 2. Modelo en espacio de estados
% Estados:
% x1 = y(t)       posicion
% x2 = y_dot(t)   velocidad

A = [0 1;
    -k/m -b/m];

B = [0;
     1/m];

C = [1 0];

D = 0;

sys = ss(A, B, C, D);

disp('============================================================')
disp('1. MATRICES DEL SISTEMA')
disp('============================================================')
disp('A ='); disp(A)
disp('B ='); disp(B)
disp('C ='); disp(C)
disp('D ='); disp(D)

%% 3. Polos del sistema en lazo abierto
polos_abierto = eig(A);

disp('============================================================')
disp('2. POLOS DEL SISTEMA EN LAZO ABIERTO')
disp('============================================================')
disp('Polos de A:')
disp(polos_abierto)

%% 4. Controlabilidad y observabilidad
Co = ctrb(A, B);
Ob = obsv(A, C);

rango_Co = rank(Co);
rango_Ob = rank(Ob);

disp('============================================================')
disp('3. CONTROLABILIDAD Y OBSERVABILIDAD')
disp('============================================================')

disp('Matriz de controlabilidad Co = [B AB]:')
disp(Co)
fprintf('Rango(Co) = %d\n', rango_Co)

if rango_Co == size(A,1)
    disp('Conclusion: el sistema es completamente CONTROLABLE.')
else
    disp('Conclusion: el sistema NO es completamente controlable.')
end

disp(' ')
disp('Matriz de observabilidad Ob = [C; CA]:')
disp(Ob)
fprintf('Rango(Ob) = %d\n', rango_Ob)

if rango_Ob == size(A,1)
    disp('Conclusion: el sistema es completamente OBSERVABLE.')
else
    disp('Conclusion: el sistema NO es completamente observable.')
end

%% 5. Diseno del controlador por realimentacion de estados
% Ley de control: u(t) = -Kx(t)
polos_controlador = [-3+3i, -3-3i];

K = place(A, B, polos_controlador);

Acl = A - B*K;

disp('============================================================')
disp('4. CONTROLADOR POR REALIMENTACION DE ESTADOS')
disp('============================================================')
disp('Polos deseados del controlador:')
disp(polos_controlador)

disp('Ganancia K obtenida:')
disp(K)

disp('Matriz A-BK:')
disp(Acl)

disp('Polos verificados de A-BK:')
disp(eig(Acl))

%% 6. Diseno del observador de Luenberger
polos_observador = [-12, -15];

L = place(A', C', polos_observador)';

Ao = A - L*C;

disp('============================================================')
disp('5. OBSERVADOR DE LUENBERGER')
disp('============================================================')
disp('Polos deseados del observador:')
disp(polos_observador)

disp('Ganancia L obtenida:')
disp(L)

disp('Matriz A-LC:')
disp(Ao)

disp('Polos verificados de A-LC:')
disp(eig(Ao))

%% 7. Solucion homogenea x(t) = e^(At)x(0)
x0 = [1; 0];

t_valores = [0 0.5 1 2 3];

disp('============================================================')
disp('6. SOLUCION HOMOGENEA x(t) = e^(At)x(0)')
disp('============================================================')
fprintf('%8s %15s %15s\n', 't(s)', 'x1=y(t)', 'x2=ydot(t)')

for i = 1:length(t_valores)
    ti = t_valores(i);
    xt = expm(A*ti)*x0;
    fprintf('%8.2f %15.4f %15.4f\n', ti, xt(1), xt(2))
end

%% 8. Simulacion temporal
t = 0:0.001:5;

% Condicion inicial real
x0 = [1; 0];

% Condicion inicial estimada del observador
xhat0 = [0; 0];

%% 8.1 Lazo abierto
[y_abierto, ~, x_abierto] = initial(sys, x0, t);

%% 8.2 Lazo cerrado con estado real
sys_control = ss(Acl, zeros(2,1), C, 0);
[y_control, ~, x_control] = initial(sys_control, x0, t);

%% 8.3 Lazo cerrado con observador
% Estado aumentado: [x; xhat]
Aaug = [A       -B*K;
        L*C     A-B*K-L*C];

x_aug0 = [x0; xhat0];

Caug = [C zeros(1,2)];

sys_obs = ss(Aaug, zeros(4,1), Caug, 0);

[y_obs, ~, x_aug] = initial(sys_obs, x_aug0, t);

x_real = x_aug(:,1:2);
x_est = x_aug(:,3:4);
error_est = x_real - x_est;

%% 9. Metricas de desempeno
ts_abierto = tiempo_establecimiento(t, y_abierto, x0(1), 0.02);
ts_control = tiempo_establecimiento(t, y_control, x0(1), 0.02);
ts_obs = tiempo_establecimiento(t, y_obs, x0(1), 0.02);

sp_abierto = sobrepico_rebote(y_abierto, x0(1));
sp_control = sobrepico_rebote(y_control, x0(1));
sp_obs = sobrepico_rebote(y_obs, x0(1));

disp('============================================================')
disp('7. METRICAS DE DESEMPENO')
disp('Respuesta a condicion inicial x0 = [1; 0]')
disp('============================================================')
fprintf('%35s %12s %12s %16s\n', 'Metrica', 'Abierto', 'Control K', 'Control+Obs')
fprintf('%35s %12.3f %12.3f %16.3f\n', ...
    'Tiempo establecimiento (s)', ts_abierto, ts_control, ts_obs)
fprintf('%35s %12.2f %12.2f %16.2f\n', ...
    'Sobrepico/rebote (%)', sp_abierto, sp_control, sp_obs)

%% 10. Graficas y guardado automatico

% ------------------------------------------------------------
% Figura 1: comparacion principal
% ------------------------------------------------------------
fig1 = figure('Name', 'Respuesta principal MSA', 'Color', 'w');

plot(t, y_abierto, '--', 'LineWidth', 1.5); hold on;
plot(t, y_control, 'LineWidth', 1.5);
plot(t, y_obs, '-.', 'LineWidth', 1.5);

grid on;
xlabel('Tiempo (s)');
ylabel('Posicion y(t) [m]');
title('Respuesta del sistema MSA: lazo abierto vs control');
legend('Lazo abierto', 'Control con K', 'Control + Observador', 'Location', 'best');

guardar_figura_jpg(fig1, carpeta_resultados, '01_respuesta_msa_lazo_abierto_control_observador.jpg');

% ------------------------------------------------------------
% Figura 2: posicion real vs estimada
% ------------------------------------------------------------
fig2 = figure('Name', 'Posicion real vs estimada', 'Color', 'w');

plot(t, x_real(:,1), 'LineWidth', 1.5); hold on;
plot(t, x_est(:,1), '--', 'LineWidth', 1.5);

grid on;
xlabel('Tiempo (s)');
ylabel('Posicion [m]');
title('Posicion real vs posicion estimada');
legend('x_1 real', 'x_1 estimada', 'Location', 'best');

guardar_figura_jpg(fig2, carpeta_resultados, '02_posicion_real_vs_estimada.jpg');

% ------------------------------------------------------------
% Figura 3: velocidad real vs estimada
% ------------------------------------------------------------
fig3 = figure('Name', 'Velocidad real vs estimada', 'Color', 'w');

plot(t, x_real(:,2), 'LineWidth', 1.5); hold on;
plot(t, x_est(:,2), '--', 'LineWidth', 1.5);

grid on;
xlabel('Tiempo (s)');
ylabel('Velocidad [m/s]');
title('Velocidad real vs velocidad estimada');
legend('x_2 real', 'x_2 estimada', 'Location', 'best');

guardar_figura_jpg(fig3, carpeta_resultados, '03_velocidad_real_vs_estimada.jpg');

% ------------------------------------------------------------
% Figura 4: error de estimacion
% ------------------------------------------------------------
fig4 = figure('Name', 'Error de estimacion', 'Color', 'w');

plot(t, error_est(:,1), 'LineWidth', 1.5); hold on;
plot(t, error_est(:,2), '--', 'LineWidth', 1.5);

grid on;
xlabel('Tiempo (s)');
ylabel('Error de estimacion');
title('Convergencia del error del observador');
legend('Error de posicion', 'Error de velocidad', 'Location', 'best');

guardar_figura_jpg(fig4, carpeta_resultados, '04_error_estimacion_observador.jpg');

%% 11. Mensaje final
disp('============================================================')
disp('8. ARCHIVOS GENERADOS')
disp('============================================================')
fprintf('Las figuras JPG fueron guardadas en:\n%s\n\n', carpeta_resultados)
disp('Archivos generados:')
disp('01_respuesta_msa_lazo_abierto_control_observador.jpg')
disp('02_posicion_real_vs_estimada.jpg')
disp('03_velocidad_real_vs_estimada.jpg')
disp('04_error_estimacion_observador.jpg')
disp('resultados_command_window.txt')

diary off;

%% ============================================================
% FUNCIONES LOCALES
%% ============================================================

function ts = tiempo_establecimiento(t, y, y0, tol)
    banda = tol*abs(y0);
    idx = find(abs(y) > banda, 1, 'last');

    if isempty(idx)
        ts = 0;
    elseif idx >= length(t)
        ts = t(end);
    else
        ts = t(idx+1);
    end
end

function sp = sobrepico_rebote(y, y0)
    rebote = -sign(y0)*y;
    sp = 100*max([0; rebote])/abs(y0);
end

function guardar_figura_jpg(figura, carpeta, nombre_archivo)
    ruta = fullfile(carpeta, nombre_archivo);

    try
        exportgraphics(figura, ruta, 'Resolution', 300);
    catch
        saveas(figura, ruta);
    end

    fprintf('Figura guardada: %s\n', ruta);
end