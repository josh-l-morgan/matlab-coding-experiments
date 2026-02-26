'start'
colormap gray

%% set up variables
fsize=100;
field=zeros(fsize,fsize);
orient=field;
width=field;
sprout=field;

%% Set up some variables
orient(fsize-10:fsize,round(fsize/2)-2:round(fsize/2)+2)=2*pi;
rad=2;
sprout(fsize-10,round(fsize/2))=1:
field(CytoSkel>0)=100;
image(field)

%% 
[sprouty,sproutx]=find(sprout==1); 
for i=1:size(sprouty,1) %run all sprouts
    dir=orient(sprouty(i),sproutx(i));
end % run all sprouts
    


'end'