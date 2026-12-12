%% save data tables 
disp('Saving data tables')
dirContents = dir ;
strIdx = (strfind({dirContents.name},'.'));
strIdx = cellfun(@isempty,strIdx);
dirContents = dirContents(strIdx);

firstDir=pwd();
DataTable=table();
for i = 1:length(dirContents)
    cd(dirContents(i,:).name)
    try
        load(dirContents(i,:).name+".mat") 
    catch
        lName=(dir('*.mat'));
        load(lName.name)
    end

    miniTable=table();
    miniTable.Genotype={dirContents(i,:).name};
    miniTable.cleanTracks={masterData.cleanTracks};
    DataTable=[DataTable;miniTable];
    miniTable = table();
    miniTable.Genotype = {dirContents(i,:).name};

    cd(firstDir)
end
disp('Saving data tables complete')

%% host seeking over time 
sbs={};
counter =1;
for x=1:height(DataTable) 
    DOI=DataTable(x,:).cleanTracks{:}; 
    numFrames=2250;
hostMatrix  = zeros(numFrames,length(DOI)); 
existMatrix = zeros(numFrames,length(DOI));  
secondBySecond=zeros(numFrames,length(DOI));
for j = 1:length(DOI)
    trackedFrames = DOI(j).trackedFrames;
    trackedFrames = trackedFrames(1:end-1,:);
    HostSeekLogical = DOI(j).HostSeekLogical;
    takeOffFrame=DOI(j).takeOffFrame;
        if ~isnan(takeOffFrame)
        secondBySecond(takeOffFrame,j)=secondBySecond(takeOffFrame,j)+1;
        end
    hostMatrix(trackedFrames,j)  = HostSeekLogical;
    existMatrix(trackedFrames,j) = 1;
end
secondBySecond=sum(secondBySecond,2);
hostCount  = sum(hostMatrix,2);    
totalCount = sum(existMatrix,2);   

hostPercent = hostCount ./ totalCount;  
hostPercent(totalCount==0) = NaN;        
takeoffPer = secondBySecond ./totalCount;

sbs{counter,1} = (1:length(hostCount))';
sbs{counter,2} = hostCount;
sbs{counter,3} = hostPercent * 100;  
sbs{counter,4} = totalCount;
sbs{counter,5} = secondBySecond;
sbs{counter,6}= takeoffPer * 100;


  counter=counter+1;
end

%% frame → second conversion

fps = 25;   
sbs_sec = {};
counter = 1;

for x = 1:size(sbs,1)

    frames      = sbs{x,1};
    hostCount   = sbs{x,2};
    totalCount  = sbs{x,4};
    takeoffNum  = sbs{x,5};
    totalFrames = length(frames);
    totalSeconds = floor(totalFrames / fps);

    % reshape is [fps × seconds]
    hostMat  = reshape(hostCount(1:totalSeconds*fps), fps, []);
    totalMat = reshape(totalCount(1:totalSeconds*fps), fps, []);
    takeMat  = reshape(takeoffNum(1:totalSeconds*fps), fps, []);

frameTakeoffRate = takeMat ./ totalMat;
frameTakeoffRate(totalMat==0) = NaN;

% Average takeoff rate of 25 frames per second
 takeoffPercentSecMean = mean(frameTakeoffRate,1,'omitnan')';
temp = frameTakeoffRate;

temp(temp <= 0) = NaN;

takeoffPercentSecMean2 = mean(temp,1,'omitnan')';
    hostPerSec  = mean(hostMat,1)';
    totalPerSec = mean(totalMat,1)';
    takePerSec  = sum(takeMat,1)';  

    hostPercentSec  = hostPerSec ./ totalPerSec;
    takeoffPercentSec = takePerSec ./ totalPerSec;
    
    hostPercentSec(totalPerSec==0) = NaN;
    takeoffPercentSec(totalPerSec==0) = NaN;
takeoffPercentSecMean2 = fillmissing(takeoffPercentSecMean2,'constant',0);
    % Store in cell
    sbs_sec{counter,1} = (1:totalSeconds)';
    sbs_sec{counter,2} = hostPerSec;
    sbs_sec{counter,3} = hostPercentSec * 100;
    sbs_sec{counter,4} = totalPerSec;
    sbs_sec{counter,5} = takePerSec;
    sbs_sec{counter,6} = takeoffPercentSec * 100;
%     sbs_sec{counter,7} = takeoffPercentSecMean * 100;
%     sbs_sec{counter,8} = takeoffPercentSecMean2 * 100;
    
    counter = counter + 1;
end
%% calculate data from frame 737 to 775
%30s
frameStart_737 = 737;
frameEnd_750   = 750;
frameStart_751 = 751;
frameEnd_775   = 775;

%62s
frameStart_1537 = 1537;
frameEnd_1550   = 1550;
frameStart_1551 = 1551;
frameEnd_1575  = 1575;

counter2 = 1;
for x = 1:size(sbs,1)

    totalCount = sbs{x,4};
    takeoffNum = sbs{x,5};
    totalRange30 = totalCount(frameStart_737:frameEnd_750);
    takeRange30  = takeoffNum(frameStart_751:frameEnd_775);
    total_30 = mean(totalRange30);
    takeoff_30 = sum(takeRange30);
    normalized_takeoff_30 = takeoff_30 / total_30;

    totalRange62 = totalCount(frameStart_1537:frameEnd_1550);
    takeRange62  = takeoffNum(frameStart_1551:frameEnd_1575);
    total_62 = mean(totalRange62);
    takeoff_62 = sum(takeRange62);
    normalized_takeoff_62 = takeoff_62 / total_62;

end


