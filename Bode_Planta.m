clear; clc; close all; 

%% Graficación de la planta de nuestro proyecto

s = tf('s'); %Declarar s como variable en Laplace

G = 11.42 / (0.146*s^2 + s);   %Funcion de transferencia de la planta

margin(G); %Bode
figure;
nyquist(G); %Nyquist

