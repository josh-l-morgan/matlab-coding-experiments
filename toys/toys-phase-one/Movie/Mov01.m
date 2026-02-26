%% Try out some movie functions

if exist('.\temp\LastFile.mat')
    load('.\temp\LastFile.mat')
    TarFile=LastFile;
    load('.\temp\Mov.mat');
else
    [DFN,DPN]=uigetfile('*.avi')
    TargFile=[DPN DFN]
    Mov=aviread(TargFile);
    save('.\temp\Mov.mat','Mov')
end

LastFile=TargFile;
save('.\temp\LastFile.mat','LastFile')
MovInfo=aviinfo(TargFile);

MovS=Mov(1:200);
%movie(MovS,1,MovInfo.FramesPerSecond)

for i=1:size(MovS,2)
    image(Mov(i).cdata),pause(.001)
end

%avifile
