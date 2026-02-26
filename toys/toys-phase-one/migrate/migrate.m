

%% Create playing field
fsize=200;  %define width of experiment area in pixels
fdepth=10;  %define depth of field
field=zeros(fsize,fsize,fdepth); %create field

%% Create Phot
'Making PhotoReceptors'
PhotNum = 1000; %create number of photoreceptors
[phot, photofield] = Photo(PhotNum, field);

%% Create Horz
'Making Horz'
HorNum = 50; %determine # of cells. 
[horz, horzfield] = Horz(HorNum, field);

for i = 1 : HorNum
end



%% Create Display
Bigger=ones(3); %to increase size of cells
Display=zeros(fsize,fsize,3);
Display(:,:,2)=horzfield*5; %Add horizontals
Display(:,:,1)=photofield*5; %Add photoreceptors
Display=convn(Display,Bigger,'same');
Display=uint8(Display);

image(Display)