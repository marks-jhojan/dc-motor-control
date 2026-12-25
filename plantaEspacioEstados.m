%% ============================================================
% CONTROL POR ESPACIO DE ESTADOS - VERSION SIMPLE
% Planta: G(s) = 11.42 / (0.146s^2 + s)
% ============================================================

clear; clc; close all;

%% Carpeta para guardar figuras
carpetaFiguras = 'figuras_estado_simple';

if ~exist(carpetaFiguras, 'dir')
    mkdir(carpetaFiguras);
end

%% ============================================================
% 1. PLANTA ORIGINAL
% ============================================================

s = tf('s');

Gs = 11.42/(0.146*s^2 + s);

disp('==============================================')
disp('PLANTA ORIGINAL')
disp('==============================================')
Gs

%% ============================================================
% 2. CONVERSION A ESPACIO DE ESTADOS
% ============================================================
% Planta:
% 0.146*theta_ddot + theta_dot = 11.42*u
%
% Estados:
% x1 = theta
% x2 = theta_dot

A = [0      1;
     0  -1/0.146];

B = [0;
     11.42/0.146];

C = [1 0];

D = 0;

sys_ss = ss(A,B,C,D);

disp('==============================================')
disp('MATRICES EN ESPACIO DE ESTADOS')
disp('==============================================')

disp('A =')
disp(A)

disp('B =')
disp(B)

disp('C =')
disp(C)

disp('D =')
disp(D)

disp('Funcion de transferencia obtenida desde espacio de estados:')
tf(sys_ss)

%% ============================================================
% 3. POLOS DE LA PLANTA ORIGINAL
% ============================================================

polos_abiertos = eig(A);

disp('==============================================')
disp('POLOS EN LAZO ABIERTO')
disp('==============================================')
disp(polos_abiertos)

%% ============================================================
% 4. CONTROLABILIDAD
% ============================================================

Mc = ctrb(A,B);
rango_Mc = rank(Mc);

disp('==============================================')
disp('CONTROLABILIDAD')
disp('==============================================')

disp('Matriz de controlabilidad:')
disp(Mc)

disp('Rango de la matriz de controlabilidad:')
disp(rango_Mc)

if rango_Mc == size(A,1)
    disp('El sistema ES completamente controlable.')
else
    disp('El sistema NO es completamente controlable.')
end

%% ============================================================
% 5. OBSERVABILIDAD
% ============================================================

Mo = obsv(A,C);
rango_Mo = rank(Mo);

disp('==============================================')
disp('OBSERVABILIDAD')
disp('==============================================')

disp('Matriz de observabilidad:')
disp(Mo)

disp('Rango de la matriz de observabilidad:')
disp(rango_Mo)

if rango_Mo == size(A,1)
    disp('El sistema ES completamente observable.')
else
    disp('El sistema NO es completamente observable.')
end

%% ============================================================
% 6. DISEÑO DEL CONTROLADOR POR ESPACIO DE ESTADOS
% ============================================================
% Ley de control:
% u = -Kx + Nbar*r
%
% Se escogen polos deseados a partir de:
% zeta = 0.9
% wn = 10 rad/s

zeta = 0.9;
wn = 10;

p1 = -zeta*wn + 1i*wn*sqrt(1-zeta^2);
p2 = -zeta*wn - 1i*wn*sqrt(1-zeta^2);

polos_deseados = [p1 p2];

K = place(A,B,polos_deseados);

Acl = A - B*K;

Nbar = -1/(C*((A-B*K)\B));

sys_cl = ss(Acl, B*Nbar, C, D);

disp('==============================================')
disp('CONTROLADOR POR REALIMENTACION DE ESTADOS')
disp('==============================================')

disp('Polos deseados:')
disp(polos_deseados)

disp('Ganancia K:')
disp(K)

disp('Matriz Acl = A - B*K:')
disp(Acl)

disp('Polos del sistema controlado:')
disp(eig(Acl))

disp('Precompensador Nbar:')
disp(Nbar)

%% ============================================================
% 7. RESPUESTA AL ESCALON DE LA PLANTA ORIGINAL
% ============================================================

t = 0:0.001:2;

fig1 = figure;
step(Gs,t)
grid on
title('Respuesta al escalon de la planta original')
xlabel('Tiempo [s]')
ylabel('Salida angular \theta(t)')

saveas(fig1, fullfile(carpetaFiguras, '01_step_planta_original.jpg'));

%% ============================================================
% 8. RESPUESTA AL ESCALON DE LA PLANTA CONTROLADA
% ============================================================

fig2 = figure;
step(sys_cl,t)
grid on
title('Respuesta al escalon de la planta controlada')
xlabel('Tiempo [s]')
ylabel('Salida angular \theta(t)')

saveas(fig2, fullfile(carpetaFiguras, '02_step_planta_controlada.jpg'));

info_cl = stepinfo(sys_cl);

disp('==============================================')
disp('METRICAS DE LA PLANTA CONTROLADA')
disp('==============================================')
disp(info_cl)

%% ============================================================
% 9. COMPARACION PLANTA ORIGINAL VS PLANTA CONTROLADA
% ============================================================

[y_original, t_original] = step(Gs,t);
[y_controlada, t_controlada] = step(sys_cl,t);

fig3 = figure;
plot(t_original, y_original, 'LineWidth', 1.5)
hold on
plot(t_controlada, y_controlada, 'LineWidth', 1.5)
grid on
legend('Planta original', 'Planta controlada', 'Location', 'northwest')
title('Comparacion entre planta original y planta controlada')
xlabel('Tiempo [s]')
ylabel('Salida angular \theta(t)')

saveas(fig3, fullfile(carpetaFiguras, '03_comparacion_original_controlada.jpg'));

%% ============================================================
% 10. POLOS EN LAZO ABIERTO Y LAZO CERRADO
% ============================================================

fig4 = figure;
plot(real(eig(A)), imag(eig(A)), 'x', 'LineWidth', 2, 'MarkerSize', 10)
hold on
plot(real(eig(Acl)), imag(eig(Acl)), 'o', 'LineWidth', 2, 'MarkerSize', 8)
grid on
legend('Polos lazo abierto', 'Polos lazo cerrado', 'Location', 'best')
title('Polos del sistema antes y despues del controlador')
xlabel('Eje real')
ylabel('Eje imaginario')

saveas(fig4, fullfile(carpetaFiguras, '04_polos_abierto_cerrado.jpg'));

%% ============================================================
% 11. RESUMEN FINAL
% ============================================================

disp('==============================================')
disp('RESUMEN FINAL')
disp('==============================================')

disp('A =')
disp(A)

disp('B =')
disp(B)

disp('C =')
disp(C)

disp('D =')
disp(D)

disp('K =')
disp(K)

disp('Nbar =')
disp(Nbar)

disp('Polos en lazo abierto:')
disp(eig(A))

disp('Polos en lazo cerrado:')
disp(eig(Acl))

disp('Figuras guardadas en:')
disp(carpetaFiguras)

disp('==============================================')
disp('SIMULACION FINALIZADA')
disp('==============================================')