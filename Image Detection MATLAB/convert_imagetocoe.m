clear;
clc;
close all;

[filename, pathname] = uigetfile({'*.jpg';'*.png';'*.bmp'}, 'Select an Image File');
if isequal(filename, 0)
    disp('User selected Cancel');
    return; 
end
fullImagePath = fullfile(pathname, filename);
disp(['Processing file: ', fullImagePath]);

originalImage = imread(fullImagePath);

if size(originalImage, 3) == 3
    grayImage = rgb2gray(originalImage);
else
    grayImage = originalImage;
end
resizedImage = imresize(grayImage, [240, 320]); 

coe_fileName = 'imagememory.coe';
fileID = fopen(coe_fileName, 'w');

fprintf(fileID, 'MEMORY_INITIALIZATION_RADIX=16;\n');
fprintf(fileID, 'MEMORY_INITIALIZATION_VECTOR=\n');

for r = 1:240 
    for c = 1:320 
        pixelValue = resizedImage(r, c);
        fprintf(fileID, '%02x\n', pixelValue);
    end
end

fprintf(fileID, ';\n');
fclose(fileID);

disp(['Success! .coe file named "' coe_fileName '" has been created.']);
imshow(resizedImage);
title('This Grayscale Image (320x240) is now in the .coe file');