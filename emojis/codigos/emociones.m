clear; clc; close all;

rutaBase = 'C:\Users\ivanv\Downloads\emojis\data';

load(fullfile(rutaBase, 'red_emojis.mat'));   

a = arduino('COM4', 'Uno');

pinLED = {'D8','D9','D10'};
nClases = numel(pinLED);

pinPos = 'D11';  
pinNeg = 'D12';  

for k = 1:nClases
    writeDigitalPin(a, pinLED{k}, 0);
end
writeDigitalPin(a, pinPos, 0);
writeDigitalPin(a, pinNeg, 0);

[archivo, ruta] = uigetfile({'*.png;*.jpg'}, 'Selecciona un emoji');
if archivo == 0
    disp('No seleccionaste nada.');
    return;
end
nombre = fullfile(ruta, archivo);

Icolor = imread(nombre);
Iproc  = Icolor;

if size(Iproc,3) == 3
    Iproc = rgb2gray(Iproc);
end

Iproc = imresize(Iproc, tam);
Iproc = imbinarize(Iproc);
x = double(Iproc(:));

y = net(x);
[~, idx] = max(y);
clase = clases{idx};

emocion = containers.Map;
emocion('lagrimita') = 'negativo';
emocion('sonrisas')  = 'positivo';
emocion('vomitin')   = 'negativo';

estado = emocion(clase);

fprintf('Clase predicha: %s\n', clase);
fprintf('Estado emocional: %s\n', estado);

numVueltas = 4;
tDelay    = 0.08;

for v = 1:numVueltas
    for k = 1:nClases
        writeDigitalPin(a, pinLED{k}, 1);
        pause(tDelay);
        writeDigitalPin(a, pinLED{k}, 0);
    end
end

writeDigitalPin(a, pinLED{idx}, 1);

if estado == "positivo"
    writeDigitalPin(a, pinPos, 1);   
    writeDigitalPin(a, pinNeg, 0);
else
    writeDigitalPin(a, pinPos, 0);
    writeDigitalPin(a, pinNeg, 1);  
end

figure;

subplot(1,3,1);
imshow(Icolor);
title('Emoji ORIGINAL');

subplot(1,3,2);
imshow(Iproc);
title(sprintf('Procesado (%s)', clase));

subplot(1,3,3);
bar(y);
xticks(1:numel(clases));
xticklabels(clases);
title('Salidas de la red');
ylabel('Activación');

sgtitle(sprintf('Emoji: %s — Emoción: %s', clase, estado));
