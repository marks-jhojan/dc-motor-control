%% Modelado en Espacio de Estados

clear all; clc; close all;
disp('=======================================================');
disp('Iniciando el analisis de los 10 sistemas de control...');
disp('=======================================================');

%% Ejercicio 1: Sistema de Segundo Orden Basico
% Ecuacion original: y'' + 3y' + 2y = u
fprintf('\n---> Analizando Ejercicio 1...\n');
A1 = [0 1; -2 -3];
B1 = [0; 1];
C1 = [1 0];
D1 = 0;
sys1 = ss(A1, B1, C1, D1);
disp('Polos del sistema (Autovalores de A):');
disp(eig(A1));

%% Ejercicio 2: Sistema con Numerador (Ceros)
% Funcion de Transferencia: (2s + 1) / (s^2 + 4s + 5)
fprintf('\n---> Analizando Ejercicio 2...\n');
% Notar como la matriz C absorbe los coeficientes del numerador
A2 = [0 1; -5 -4];
B2 = [0; 1];
C2 = [1 2];
D2 = 0;
sys2 = ss(A2, B2, C2, D2);
disp('Sistema creado correctamente.');

%% Ejercicio 3: Sistema de Tercer Orden
% Funcion de Transferencia: 5 / (s^3 + 6s^2 + 11s + 6)
fprintf('\n---> Analizando Ejercicio 3...\n');
A3 = [0 1 0; 0 0 1; -6 -11 -6];
B3 = [0; 0; 1];
C3 = [5 0 0];
D3 = 0;
sys3 = ss(A3, B3, C3, D3);
disp('Polos calculados a mano: -1, -2, -3. Polos en MATLAB:');
disp(eig(A3));

%% Ejercicio 4: Numerador de la forma 3s + 6
% Funcion de Transferencia: (3s + 6) / (s^2 + 5s + 6)
fprintf('\n---> Analizando Ejercicio 4...\n');
A4 = [0 1; -6 -5];
B4 = [0; 1];
C4 = [6 3];
D4 = 0;
sys4 = ss(A4, B4, C4, D4);
disp('Sistema creado correctamente.');

%% Ejercicio 5: Sistema Marginalmente Estable (Polo en el origen)
% Funcion de Transferencia: 10 / (s^2 + 4s)
fprintf('\n---> Analizando Ejercicio 5...\n');
% Correccion aplicada: La ganancia 10 esta en B, y C queda limpia en 1.
A5 = [0 1; 0 -4];
B5 = [0; 10];
C5 = [1 0];
D5 = 0;
sys5 = ss(A5, B5, C5, D5);
disp('Polos del sistema (Notar el autovalor cero en el origen):');
disp(eig(A5));

%% Ejercicio 6: Ecuacion Diferencial Estandar
% Ecuacion: y'' + 4y' + 3y = u
fprintf('\n---> Analizando Ejercicio 6...\n');
A6 = [0 1; -3 -4];
B6 = [0; 1];
C6 = [1 0];
D6 = 0;
sys6 = ss(A6, B6, C6, D6);
disp('Sistema creado correctamente.');

%% Ejercicio 7: Modelo Cinematico y Dinamico
% Ecuacion: q'' + 2q' + 5q = u
fprintf('\n---> Analizando Ejercicio 7...\n');
% A7 refleja cambios de posicion y suma de fuerzas (aceleracion)
A7 = [0 1; -5 -2];
B7 = [0; 1];
C7 = [1 0];
D7 = 0;
sys7 = ss(A7, B7, C7, D7);
disp('Sistema creado correctamente.');

%% Ejercicio 8: Entrada en Derivada (El Truco Matematico)
% Ecuacion: y'' + 2y' + y = u'
fprintf('\n---> Analizando Ejercicio 8...\n');
% Cambio de variable x2 = y' - u aplicado. Afecta directamente a la matriz B.
A8 = [0 1; -1 -2];
B8 = [1; -2];
C8 = [1 0];
D8 = 0;
sys8 = ss(A8, B8, C8, D8);
disp('Sistema con cambio de variable creado correctamente.');

%% Ejercicio 9: Sistema con Autovalores Repetidos
% Ecuacion: y''' + 3y'' + 3y' + y = u
fprintf('\n---> Analizando Ejercicio 9...\n');
A9 = [0 1 0; 0 0 1; -1 -3 -3];
B9 = [0; 0; 1];
C9 = [1 0 0];
D9 = 0;
sys9 = ss(A9, B9, C9, D9);
disp('Polos del sistema (Deberian ser tres raices en -1):');
disp(eig(A9));

%% Ejercicio 10: Modelo Fisico de Motor DC
% Ecuaciones fisicas acopladas (Mecanica y Electrica)
fprintf('\n---> Analizando Ejercicio 10 (Motor DC)...\n');
% Variable de interes definida en salida: Velocidad angular (x1)
A10 = [-0.5 2; 0 -3];
B10 = [0; 1];
C10 = [1 0];
D10 = 0;
sys10 = ss(A10, B10, C10, D10);

% Verificacion de Controlabilidad y Observabilidad
Co = ctrb(A10, B10);
Ob = obsv(A10, C10);

disp('Matriz de Controlabilidad (Co):');
disp(Co);
fprintf('Determinante de Co: %f (Diferente de cero -> Totalmente Controlable)\n', det(Co));

disp('Matriz de Observabilidad (Ob):');
disp(Ob);
fprintf('Determinante de Ob: %f (Diferente de cero -> Totalmente Observable)\n', det(Ob));

disp('=======================================================');
disp('  Analisis finalizado con exito.');
disp('=======================================================');