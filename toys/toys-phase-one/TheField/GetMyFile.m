function[TFN TPN] = GetMyFile()



%% Get Folder 

if ~exist('.\temp'), mkdir('.\temp'),end

if exist('.\temp\LastFile.mat')
     load(['.\temp\LastFile.mat']);
     if exist('LastFile')
        [TFN TPN]=uigetfile(LastFile);
     else
         [TFN TPN]=uigetfile;
     end
else
    [TFN TPN]=uigetfile;
end

FN= [TPN TFN];

LastFile=FN;
if LastFile>0
save('.\temp\LastFile.mat','LastFile')
end
