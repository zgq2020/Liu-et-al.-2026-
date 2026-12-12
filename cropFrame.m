function [cFrame, offset] = cropFrame(frame, cDims)
% cropFrame (RECOMMENDED FINAL VERSION)
% Supported:
%   1) Rectangular ROI: [x y w h]
%   2) Polygonal ROI: N×2 vertex coordinates
%
% Design principles:
%   - All ROIs are ultimately unified as “cropping to the bounding box”
%   - Do not use poly2mask (to avoid issues with inconsistent data types and backgrounds)
%
% Output:
%   cFrame : cropped image
%   offset : [xOffset yOffset]

    % -----------------------------
    % Case 1: Rectangular ROI [x y w h]
    % -----------------------------
    if isvector(cDims) && numel(cDims) == 4
        x = round(cDims(1));
        y = round(cDims(2));
        w = round(cDims(3));
        h = round(cDims(4));

        x = max(1, x);
        y = max(1, y);
        xmax = min(size(frame,2), x + w);
        ymax = min(size(frame,1), y + h);

        cFrame = frame(y:ymax, x:xmax, :);
        offset = [x y];
        return
    end

    % -----------------------------
    % Case 2: Polygonal ROI (N×2)
    % -----------------------------
    if size(cDims,2) ~= 2
        error('ROI must be [x y w h] or N×2 polygon vertices.');
    end

    xmin = floor(min(cDims(:,1)));
    xmax = ceil(max(cDims(:,1)));
    ymin = floor(min(cDims(:,2)));
    ymax = ceil(max(cDims(:,2)));

    xmin = max(1, xmin);
    ymin = max(1, ymin);
    xmax = min(size(frame,2), xmax);
    ymax = min(size(frame,1), ymax);

    cFrame = frame(ymin:ymax, xmin:xmax, :);
    offset = [xmin ymin];
end
