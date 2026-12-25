clc;
clear;
close all;

% Modelo en espacio de estados
A = [ 0   1   0;
      0   0   1;
     -6 -11  -6];

B = [0; 0; 10];
C = [1 0 0];
D = 0;

% Polos deseados
p = [-2 + 1j*2*sqrt(3),
     -2 - 1j*2*sqrt(3),
     -10];

% Ganancia de realimentación u = -Kx
K = place(A,B,p);

disp('Matriz de ganancias K:');
disp(K);

% Verificación de los polos en lazo cerrado
A_cl = A - B*K;
polos_obtenidos = eig(A_cl);

disp('Polos obtenidos:');
disp(polos_obtenidos);