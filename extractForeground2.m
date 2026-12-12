function cframe = extractForeground2(frame,arenaModel,cDims)
% a = 0.2;
a = 0.38;
coeff = a;


gFrame = im2gray(frame);
arenaModel(~cDims) = 0;

meanIntensity = mean(gFrame(:));
Thresh = meanIntensity * coeff; 

cframe = imabsdiff(arenaModel, gFrame);
cframe(cframe > Thresh) = 255;
cframe(cframe <= Thresh) = 0;


% cframe = imerode(cframe, strel('disk', 3));
cframe = imerode(cframe, strel('rectangle', [2 2]));

cframe = imfill(cframe,'holes');
cframe = bwareaopen(cframe, 30);
cframe = logical(cframe);
end