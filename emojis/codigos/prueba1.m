
clear; clc; close all;


rutaBase = 'C:\Users\ivanv\Downloads\emojis\data';
clases = {'lagrimita','sonrisas','vomitin'};

tam = [16 16];

figure;
idxSubplot = 1;

for i = 1:numel(clases)

    carpetaClase = fullfile(rutaBase, 'data');

    patron = fullfile(carpetaClase, [clases{i} '*.png']);
    archivos = dir(patron);

    fprintf("Clase '%s': %d archivos encontrados.\n", clases{i}, numel(archivos));

    for k = 1:numel(archivos)

        nombre = fullfile(archivos(k).folder, archivos(k).name);

        I = imread(nombre);

        if size(I,3) == 3
            I = rgb2gray(I);
        end

        Ires = imresize(I, tam);

        subplot(numel(clases), max(3, numel(archivos)), idxSubplot);
        imshow(Ires);
        title(archivos(k).name, 'Interpreter', 'none');
        idxSubplot = idxSubplot + 1;
    end
end
