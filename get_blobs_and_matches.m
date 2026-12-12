%% this code runs the blob detection and matching 
vid = VideoReader(vidName); %read in video 

%generate mode background model
BackgroundModel2

%% Modified parameters
erode = 1; % The parameters of the white-and-black model are used for erosion operations in image processing to reduce the size of detected objects.
sens = 0.2;% A sensitivity parameter of the white-and-black model is used for image segmentation to control the threshold of binarization.

%get dimensions for ROI in cage 
% Get the cage back-panel region corresponding to the video. The original code was [ 1 y w h], and after modification it is the coordinates of the four vertices.
cDims=(Params.Zones{foldNumber}); 

%% detecting 
try
    release(hblob)
    clear(hblob)
end

%Blob提取
hblob = vision.BlobAnalysis(...
    'CentroidOutputPort', true, ...
    'AreaOutputPort', true, ...
    'BoundingBoxOutputPort', true, ...
    'MinimumBlobAreaSource', 'Property',...
    'MajorAxisLengthOutputPort',true,...
    'MinorAxisLengthOutputPort',true,...
    'BoundingBoxOutputPort',true,...
    'EccentricityOutputPort',true,...
    'OrientationOutputPort',true,...
    'MinimumBlobArea', 50, ...
    'MaximumBlobArea', 500, ...
    'MaximumCount',1000000);%blob detector

vid.CurrentTime = 0;%set video to first frame 
data = cell(vid.NumFrames,1);%create container for blob data 
counter = 1;%initialize counter for blobs
bModelCounter=1; %initialize counter for background model

med_model=med_model_store{bModelCounter};%get first background model. Retrieve the bModelCounter-th background model from the background model set med_model_store
cMed_model=cropFrame(med_model,cDims); %crop background model. Crop the entire frame background image to the ROI where the mosquitoes are active (the cage back panel)
cMed_model_bi=imbilatfilt(cMed_model); %filter background model. Apply bilateral filtering to the cropped background model. cMed_model_bi does not seem to be used later on.

numFrames=vid.NumFrames; %get total frames in vid 获

% h=fspecial('log',40,3.5);%create structuring element for image convolution 

for nn=1:numFrames
    disp("Getting blobs for frame "+num2str(counter));

    frame = im2gray(readFrame(vid));%read in frame
    cFrame=cropFrame(frame,cDims);%crop frame
    %% Background model
    ccframe = extractForeground2(cFrame,uint8(cMed_model),cDims); 
 %% white-and-black model
       [BW] = segmentImage5v1(cFrame,erode,sens);
       se = strel('rectangle',[2 2]);
%        se = strel('disk',2);
       BW = imerode(BW, se);
       BW_inv = ~BW;

%% Combine the results of the two models
    logFrame = ccframe | BW_inv;

%     bModel=imhistmatch(cMed_model,cFrame);%match frame intensity to background model 直方图匹配
%     dframe=imabsdiff(bModel,cFrame);%get absolute diff. between frame and background model 背景差分
%     J = rescale(conv2(dframe,h,'same'));%convolve frame and rescale pixel values 只有最暗的 0.6% 像素被认为是前景
%     Thresh = prctile(J,.6,"all");%identify foreground pixel threshold 小于阈值的是前景，大于的是背景
%     logFrame=J<Thresh;%segment image
    
    %get blobs and store in cell array 
    [Areas,CTs,BB,MALs,MiALs,Orients,Ecens] = hblob(logFrame); %blob检测

% Visualize the extracted blobs
    for i = 1:size(Areas,1)
        moi = logFrame(BB(i,2):BB(i,2)+BB(i,4)-1,BB(i,1):BB(i,1)+BB(i,3)-1);
        maskedImage = imcomplement(cFrame(BB(i,2):BB(i,2)+BB(i,4)-1,BB(i,1):BB(i,1)+BB(i,3)-1));
        maskedImage(~moi) = 0;
    end
    logFrame = im2uint8(logFrame);
    showIm = imshowpair(cFrame,logFrame);
    text(size(cFrame, 2) - 100, size(cFrame, 1) - 10, sprintf('Frame: %d', counter), ...
    'Color', 'white', 'FontSize', 10, 'HorizontalAlignment', 'right'); % Display video frame
    drawnow()
%     writeVideo(outputVideo, logFrame);%%
    delete(showIm);

    data{counter,1} = [double(Areas),double(CTs),double(BB),double(MALs),double(MiALs),double(Orients),double(Ecens)];%存储blob信息
    counter = counter + 1; %increment counter
    
    %check whether background model should be updated 
    if counter>FrameSteps(bModelCounter,2)
        bModelCounter=bModelCounter+1;
        bModelCounter=min(bModelCounter,size(FrameSteps,1));
        med_model=med_model_store{bModelCounter};
        cMed_model=cropFrame(med_model,cDims);
        cMed_model_bi=imbilatfilt(cMed_model);
    end
end

%% matching 
% Match blobs across video frames 
counter = 1;%create counter for pulling blob data 
speedThresh = Params.speedThresh; %get speed threshold for matching 
invisibleLength=Params.invisibleLength;%how many frames before we stop trying to match to object

[tracks] = creatFirstTrack2_kalman(data); %create empty structure for track data 
[sTracks]=createStoreTracks();%create empty structure for stored tracks 
[sTracks] = storeTracks2(tracks,sTracks,counter,[]); %store first set of empty tracks 

nextId = size(tracks,1)+1;%get next mosquito ID
GO = 1;
while GO == 1 && counter< size(data,1)
    disp("Matching mosquitoes for frame "+num2str(counter))
    counter = counter + 1; %increment counter
    DT = data{counter,1}; %get blob data 
    
    %predict location based on Kalman Filter
    [tracks] = predictLocation_model_kalman(tracks);
    
    [assignments,unassignedTracks,unassignedDetections] = ...
    assignDetection3(tracks,DT,speedThresh);
    
    %update assigned tracks 
    [tracks] = updateAssignment3(tracks,assignments,DT);
    
    %update unassigned tracks
    [tracks,del_ids] = confusingtracks(tracks,unassignedTracks,invisibleLength);

    %create new tracks
    [tracks,nextId] = newTracks2_kalman(tracks,unassignedDetections,DT,nextId);

    %store tracks
    [sTracks] = storeTracks2(tracks,sTracks,counter,del_ids); %create empty structure for stored data 
 
end

%clean up sTracks data (keep tracks that are visible for over a second)
minVisibleFrames = Params.minVisibleFrames; %minimum number of visible frames 
[cleanTracks] = cleanSTracks2(sTracks,minVisibleFrames);

%% annotate cleanTracks object with takeoffs 
% The next frame after the last detection of the mosquito in the trajectory (operationally defined as the takeoff frame)
% Add a takeoff frame count to the trajectories in cleanTracks
[cleanTracks] = findTakeOffs2(cleanTracks,numFrames);%find takeoff frame

%annotate cleanTracks with searching behavior 
% HostSeekSpeed=0.2;%speed threshold for searching 
HostSeekSpeed=0.3;
[cleanTracks]=getHostSeeking2(cleanTracks,HostSeekSpeed);% Determine whether each frame is in hostseek state

%annotate cleanTracks with vector of travel 
[cleanTracks]=getTravelVector(cleanTracks);% Add a “direction angle time series” corresponding to the number of track frames for cleanTracks

%write video with tracking results (optional) 
display_data_HS
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        



