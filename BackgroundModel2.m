%% this code generates the background model
numModels = 1; % Divide the entire video into 3 segments, and generate a background model for each segment
FrameStep = round(vid.NumFrames/numModels); % Number of frames covered by each background model
FrameSteps = nan(numModels,2); % FrameSteps(i,:) = [Start frame, end frame]

minIdx = 1; 
for i = 1:numModels
    maxIdx = min(minIdx + FrameStep, vid.NumFrames);
    FrameSteps(i,:) = [minIdx, maxIdx];
    minIdx = maxIdx;
end

%% Randomly sample frames in each time interval
fIdx = {}; % Random frame number corresponding to each background model
for i = 1:numModels
    fIdx{i} = sort(randi([FrameSteps(i,1), FrameSteps(i,2)], 100, 1)');
end

%% Generate the median background model for each time period
med_model_store = {}; 

for j = 1:numModels

    frame_id = fIdx{j};
    vid.CurrentTime = 0;

    im_rep = [];

    for i = 1:length(frame_id)
        get_im = rgb2gray(read(vid, frame_id(i)));
        im_rep(:,:,i) = get_im;
    end

    disp("Calculating background model number " + num2str(j))
    med_model = uint8(median(im_rep, 3));
    med_model_store{j} = med_model;

    %% ===== Display background model =====
    figure;
    imshow(med_model, []);
    title(['Background Model ', num2str(j)]);
    drawnow;

    %% ===== Whether to enter Modify Background Model =====
    modify_background = input( ...
        ['Modify background model ', num2str(j), '? (y/n): '], 's');

    if strcmpi(modify_background, 'y')
        disp('Entering background modification mode...');

        while true
            disp('Drag rectangle to select region, double-click to confirm');
            h = imrect;
            position = wait(h);

            x1 = round(position(1));
            y1 = round(position(2));
            x2 = round(position(1) + position(3));
            y2 = round(position(2) + position(4));

            disp('Enter frame time (seconds) used for filling:');
            t_fill = input('');
            frame_fill = round(t_fill * vid.FrameRate);

            if frame_fill < 1 || frame_fill > vid.NumFrames
                warning('Frame out of range, skipping.');
                continue;
            end

            fill_frame = rgb2gray(read(vid, frame_fill));
            fill_region = fill_frame(y1:y2, x1:x2);

            smoothed_region = imgaussfilt(fill_region, 1);

            med_model(y1:y2, x1:x2) = smoothed_region;

            figure;
            imshow(med_model, []);
            title(['Modified Background Model ', num2str(j)]);
            drawnow;

            cont = input('Fill another region? (y/n): ', 's');
            if strcmpi(cont, 'n')
                break;
            end
        end
    end
    
    med_model_store{j} = med_model;
end

disp('Background Model Complete')