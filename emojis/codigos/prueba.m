clear; clc; close all;

rutaBase = 'C:\Users\ivanv\OneDrive\Documents\emojis\data';

clases = {'lagrimita','sonrisas','vomitin'};
nClases = numel(clases);

tam = [16 16];   

X = [];   
T = [];   

for i = 1:nClases
    
    carpetaData = fullfile(rutaBase, 'data');
    patron = fullfile(carpetaData, [clases{i} '*.png']);
    archivos = dir(patron);
    
    if isempty(archivos)
        fprintf('No se encontraron imágenes para la clase "%s".\n', clases{i});
        continue;
    else
        fprintf('Clase "%s": %d imágenes encontradas.\n', clases{i}, numel(archivos));
    end
    
    for k = 1:numel(archivos)
        nombre = fullfile(archivos(k).folder, archivos(k).name);
        
        I = imread(nombre);
        if size(I,3) == 3
            I = rgb2gray(I);
        end
        
        I = imresize(I, tam);
        I = imbinarize(I);     
        x = double(I(:));      
        X(:, end+1) = x;
        
        t = zeros(nClases,1);
        t(i) = 1;
        T(:, end+1) = t;
    end
end

fprintf('Se cargaron %d imágenes en total.\n', size(X,2));

hiddenLayerSize = 10;        
net = patternnet(hiddenLayerSize);

net.trainParam.goal   = 1e-3;
net.trainParam.epochs = 1000;
net.trainParam.show   = 25;

net.divideParam.trainRatio = 0.8;
net.divideParam.valRatio   = 0.1;
net.divideParam.testRatio  = 0.1;

[net, tr] = train(net, X, T);

Y = net(X);
[~, clase_pred] = max(Y);
[~, clase_real] = max(T);

accuracy = sum(clase_pred == clase_real) / numel(clase_real);
fprintf('Exactitud total: %.2f %%\n', accuracy*100);

figure;
plotconfusion(T, Y);
title('Matriz de confusión - Emojis');

save(fullfile(rutaBase, 'red_emojis.mat'), 'net', 'clases', 'tam');
disp('Red guardada en red_emojis.mat');
