%function for selecting ROI (back wall) of each mosquito cage
function [Params] = getzones(Params)
Zones = {};
for foldNumber = 1:length(Params.Folders)
    cd(Params.Folders{foldNumber});
    vidName = Params.vidNames{foldNumber}{1};
    vid = VideoReader(vidName);
    zFrame = readFrame(vid);
    zFrame = insertText(zFrame,[50 1],'Select back wall of cage','FontSize',20);
    imshow(zFrame)
    hold on

    % ---- Manually click the 4 dots ----
    z1 = zeros(4,2);
    for i = 1:4
        z1(i,:) = rginput(1);   % [x y]
        z1(i,:) = round(z1(i,:));

        % Draw click points (small circles)
        zFrame = insertShape(zFrame, ...
            'FilledCircle', [z1(i,:) 10], ...
            'Color','red');

        imshow(zFrame)
        drawnow()
    end

    % Optional: Connect the four points into a closed polygon to make it easier to confirm
    zFrame = insertShape(zFrame, ...
        'Polygon', z1(:)', ...
        'LineWidth', 2, ...
        'Color','green');

    imshow(zFrame)
    drawnow()

    % ---- Save the coordinates of the four vertices ----
    Zones{foldNumber} = z1;   % 4×2


    cd(Params.FirstDir)
    close all
end
Params.Zones = Zones';

close all
end