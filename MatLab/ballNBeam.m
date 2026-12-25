%% 1. DEFINICIÓN DEL SISTEMA ORIGINAL
% (Reemplaza K con el valor real calculado de tu planta)
K = 1; 

% Matrices de Espacio de Estados
A = [0 1; 0 0];
B = [0; K];
C = [1 0];
D = 0;

% Crear el modelo del sistema en MATLAB
sys_original = ss(A, B, C, D);

% Analizar los polos (eigenvalues) de la matriz A
polos_originales = eig(A);
disp('Polos del sistema original:');
disp(polos_originales);

% Gráfica del comportamiento natural (Respuesta al escalón)
figure(1);
step(sys_original);
title('Sistema ANTES del control (Lazo Abierto)');
ylabel('Posición de la bola (r)');
grid on;


%% 2. ANÁLISIS DE REQUISITOS Y POLOS DESEADOS

% Requisito 1: Sobreimpulso Mp < 5% (0.05)
% La fórmula es zeta = sqrt( (ln(Mp)^2) / (pi^2 + ln(Mp)^2) )
% Para asegurar, usaremos un valor ligeramente más estricto: zeta = 0.707
zeta = 0.707; 

% Requisito 2: Tiempo de establecimiento ts < 3s
% La fórmula al 2% es: ts = 4 / (zeta * Wn)
% Despejando Wn > 4 / (3 * 0.707) = 1.88 rad/s
% Para tener margen de seguridad y cumplir sobradamente, elegimos Wn = 2 rad/s
Wn = 2; 

% Calculamos los polos deseados con la fórmula estándar:
% s = -zeta*Wn +/- j*Wn*sqrt(1 - zeta^2)
p1 = -zeta*Wn + 1i * Wn * sqrt(1 - zeta^2);
p2 = -zeta*Wn - 1i * Wn * sqrt(1 - zeta^2);

polos_deseados = [p1; p2];

disp('Los polos deseados para cumplir los requisitos son:');
disp(polos_deseados);

%% 3. DISEÑO DEL CONTROLADOR (Realimentación de Estados)

% Calculamos la ganancia del controlador Kc
Kc = place(A, B, polos_deseados);
disp('La matriz de ganancias del controlador [k1 k2] es:');
disp(Kc);

% Sistema en Lazo Cerrado (A_cl = A - B*Kc)
A_cl = A - B*Kc;

% Compensador de prealimentación (Nbar)
% Al usar realimentación de estados, a veces el sistema se estabiliza pero no
% llega exactamente a la referencia (error en estado estacionario). 
% Esta ganancia 'Nbar' escala la entrada para que el error sea cero.
Nbar = -inv(C * inv(A_cl) * B);

% Crear el nuevo modelo del sistema controlado
sys_controlado = ss(A_cl, B*Nbar, C, D);

%% 4. VERIFICACIÓN Y COMPARACIÓN

% Gráfica del sistema controlado
figure(2);
step(sys_controlado);
title('Sistema DESPUÉS del control (Lazo Cerrado)');
ylabel('Posición de la bola (r)');
grid on;

% Extraer la información de la gráfica para ver si cumplimos
info_respuesta = stepinfo(sys_controlado);

disp('--- RESULTADOS FINALES ---');
fprintf('Tiempo de establecimiento (ts): %.3f segundos (Requisito < 3s)\n', info_respuesta.SettlingTime);
fprintf('Sobreimpulso (Overshoot): %.3f %% (Requisito < 5%%)\n', info_respuesta.Overshoot);

% Comprobación lógica
if (info_respuesta.SettlingTime < 3) && (info_respuesta.Overshoot < 5)
    disp('¡ÉXITO! El controlador cumple con todos los requisitos del profesor.');
else
    disp('ADVERTENCIA: Revisa los valores, algún requisito no se cumplió.');
end