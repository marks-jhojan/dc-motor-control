clear; clc; close all;

%% ============================================================
% CONTROL DE VELOCIDAD DE MOTOR DC EN ESPACIO DE ESTADOS
% ============================================================

%% --- a. Datos del sistema ---
J = 0.015;     % Momento de inercia del rotor [kg*m^2]
b = 0.09;      % Fricción viscosa [N*m*s/rad]
R = 1;         % Resistencia eléctrica [ohm]
L = 0.5;       % Inductancia eléctrica [H]
Km = 0.01;     % Constante de torque y fuerza contraelectromotriz

%% --- b. Función de transferencia Omega(s)/V(s) ---
% G(s) = K / (J*L*s^2 + (J*R + b*L)*s + (b*R + K^2))

num = Km;
den = [J*L, (J*R + b*L), (b*R + Km^2)];

G = tf(num, den);

disp('--- b. Función de transferencia Omega(s)/V(s) ---');
G

% También se muestra normalizada
G_normalizada = tf(num/(J*L), den/(J*L));

disp('Función de transferencia normalizada:');
G_normalizada

%% --- d.ii. Matrices A, B, C y D ---
% Estados:
% x1 = omega(t)  -> velocidad angular
% x2 = i(t)      -> corriente de armadura

A = [-b/J,   Km/J;
     -Km/L, -R/L];

B = [0;
     1/L];

C = [1, 0];

D = 0;

sys_abierto = ss(A, B, C, D);

disp('--- d.ii. Matrices del sistema en espacio de estados ---');
disp('Matriz A:');
disp(A);

disp('Matriz B:');
disp(B);

disp('Matriz C:');
disp(C);

disp('Matriz D:');
disp(D);

%% --- c. Análisis del sistema ---
disp('--- c. Análisis del sistema ---');

% c.ii. Polos en lazo abierto
polos_abierto = eig(A);

disp('c.ii. Polos en lazo abierto:');
disp(polos_abierto);

if all(real(polos_abierto) < 0)
    disp('Conclusión lazo abierto: El sistema es estable porque todos sus polos tienen parte real negativa.');
else
    disp('Conclusión lazo abierto: El sistema NO es estable.');
end

% c.i. Respuesta en lazo abierto
figure(1);
step(sys_abierto);
title('c.i. Respuesta en Lazo Abierto');
ylabel('Velocidad Angular \omega (rad/s)');
xlabel('Tiempo (s)');
grid on;

% Sistema en lazo cerrado natural con realimentación unitaria
sys_cerrado_natural = feedback(sys_abierto, 1);

% c.iv. Polos en lazo cerrado natural
polos_cerrado = pole(sys_cerrado_natural);

disp('c.iv. Polos en lazo cerrado natural:');
disp(polos_cerrado);

if all(real(polos_cerrado) < 0)
    disp('Conclusión lazo cerrado natural: El sistema es estable porque todos sus polos tienen parte real negativa.');
else
    disp('Conclusión lazo cerrado natural: El sistema NO es estable.');
end

% c.iii. Respuesta en lazo cerrado natural
figure(2);
step(sys_cerrado_natural);
title('c.iii. Respuesta en Lazo Cerrado Natural');
ylabel('Velocidad Angular \omega (rad/s)');
xlabel('Tiempo (s)');
grid on;

%% --- d.iii, d.iv, d.v y d.vi. Controlabilidad y observabilidad ---
disp('--- d. Controlabilidad y Observabilidad ---');

% Matriz de controlabilidad
Mc = ctrb(A, B);
rango_Mc = rank(Mc);

disp('d.iii. Matriz de controlabilidad:');
disp(Mc);

disp('d.iv. Rango de la matriz de controlabilidad:');
disp(rango_Mc);

if rango_Mc == size(A,1)
    disp('d.v. Conclusión: El sistema es completamente controlable.');
else
    disp('d.v. Conclusión: El sistema NO es completamente controlable.');
end

% Matriz de observabilidad
Mo = obsv(A, C);
rango_Mo = rank(Mo);

disp('d.vi. Matriz de observabilidad:');
disp(Mo);

disp('d.vi. Rango de la matriz de observabilidad:');
disp(rango_Mo);

if rango_Mo == size(A,1)
    disp('d.vi. Conclusión: Sí es posible reconstruir todos los estados midiendo únicamente la salida.');
else
    disp('d.vi. Conclusión: No es posible reconstruir todos los estados únicamente con la salida.');
end

%% --- e. Requerimientos de diseño ---
disp('--- e. Requerimientos de diseño ---');

Ts_req = 1.5;       % Tiempo de asentamiento menor a 1.5 s
Mp_req = 0.10;      % Sobrepaso menor al 10%
ess_req = 0;        % Error de estado estable 0%

fprintf('Tiempo de asentamiento requerido: Ts < %.2f s\n', Ts_req);
fprintf('Sobrepaso requerido: Mp < %.2f %%\n', Mp_req*100);
fprintf('Error de estado estable requerido: ess = %.2f %%\n', ess_req);

%% --- f. Diseño del controlador en espacio de estados ---
disp('--- f. Diseño del controlador en espacio de estados ---');

% IMPORTANTE:
% Se diseña con Mp = 8% para que no quede justo en el límite del 10%.
Mp_diseno = 0.08;
Ts_diseno = 1.5;

% f.i. Cálculo del coeficiente de amortiguamiento
zeta = sqrt((log(Mp_diseno)^2) / (pi^2 + log(Mp_diseno)^2));

% f.i. Cálculo de la frecuencia natural
Wn = 4 / (zeta * Ts_diseno);

% f.i. Polos deseados
p1 = -zeta*Wn + 1i*Wn*sqrt(1 - zeta^2);
p2 = -zeta*Wn - 1i*Wn*sqrt(1 - zeta^2);

polos_deseados = [p1 p2];

disp('f.i. Coeficiente de amortiguamiento zeta:');
disp(zeta);

disp('f.i. Frecuencia natural Wn:');
disp(Wn);

disp('f.i. Polos deseados:');
disp(polos_deseados);

%% --- f.ii. Cálculo de la matriz de realimentación K ---
K = place(A, B, polos_deseados);

disp('Matriz de realimentación K:');
disp(K);

% Matriz del sistema controlado
A_cl = A - B*K;

% Ganancia de prealimentación Nbar para eliminar error estacionario
Nbar = -1 / (C * (A_cl \ B));

disp('Ganancia de prealimentación Nbar:');
disp(Nbar);

% Sistema controlado
sys_controlado = ss(A_cl, B*Nbar, C, D);

%% --- f.iii. Verificación del controlador ---
disp('--- f.iii. Verificación del controlador ---');

% Polos del sistema controlado
polos_controlado = eig(A_cl);

disp('Polos reales del sistema controlado:');
disp(polos_controlado);

% Respuesta al escalón del sistema controlado
figure(3);
step(sys_controlado);
title('f.iii. Verificación: Controlador en Espacio de Estados');
ylabel('Velocidad Angular \omega (rad/s)');
xlabel('Tiempo (s)');
grid on;

% Información de desempeño
info = stepinfo(sys_controlado);

% Valor final y error estacionario
valor_final = dcgain(sys_controlado);
ess = abs(1 - valor_final) * 100;

fprintf('Tiempo de asentamiento obtenido: %.3f s\n', info.SettlingTime);
fprintf('Sobrepaso obtenido: %.3f %%\n', info.Overshoot);
fprintf('Valor final obtenido: %.4f\n', valor_final);
fprintf('Error de estado estable obtenido: %.4f %%\n', ess);

%% --- Verificación automática de cumplimiento ---
disp('--- Verificación de requisitos ---');

if info.SettlingTime < Ts_req
    disp('Cumple Ts: El tiempo de asentamiento es menor a 1.5 segundos.');
else
    disp('No cumple Ts: El tiempo de asentamiento supera 1.5 segundos.');
end

if info.Overshoot < Mp_req*100
    disp('Cumple Mp: El sobrepaso es menor al 10%.');
else
    disp('No cumple Mp: El sobrepaso es mayor o igual al 10%.');
end

if ess < 0.01
    disp('Cumple ess: El error de estado estable es aproximadamente 0%.');
else
    disp('No cumple ess: Existe error de estado estable.');
end