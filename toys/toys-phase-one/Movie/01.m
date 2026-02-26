%% Try out some movie functions

if exist('.\temp\LastFile.mat')
    TargFile=load('.\temp\LastFile.mat')
else
    'hey'
   TargFile=uigetfile()
end
LastFile=TargFile;
save('.\temp\LastFile.mat',LastFile)

Mov=aviread(TargFile);
MovInfo=aviinfo(TargFile);

%avifile
