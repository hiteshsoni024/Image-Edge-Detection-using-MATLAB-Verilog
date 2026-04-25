clear;
clc;
close all;


[filename, pathname] = uigetfile({'*.jpg';'*.png';'*.bmp';'*.tif'}, 'Select an Image File');

if isequal(filename, 0)
    disp('User selected Cancel');
    return; 
end

fullImagePath = fullfile(pathname, filename);
disp(['User selected: ', fullImagePath]);


originalImage = imread(fullImagePath);

if size(originalImage, 3) == 3 
    grayImage = rgb2gray(originalImage);
else
    grayImage = originalImage; 
end
resizedImage = imresize(grayImage, [480, 640]);

I = double(resizedImage);

Gx_kernel = [-1, 0, +1;
             -2, 0, +2;
             -1, 0, +1];

Gy_kernel = [-1, -2, -1;
              0,  0,  0;
             +1, +2, +1];

Gx_result = conv2(I, Gx_kernel, 'same');
Gy_result = conv2(I, Gy_kernel, 'same');

gradientMagnitude = abs(Gx_result) + abs(Gy_result);

threshold_value = 100;
edgeImage = gradientMagnitude > threshold_value;

subplot(1, 2, 1); 
imshow(resizedImage);
title('Original Grayscale Image (640x480)');

subplot(1, 2, 2);
imshow(edgeImage);
title(['Edge Detected Image (Threshold = ' num2str(threshold_value) ')']);