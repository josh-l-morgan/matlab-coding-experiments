function[phot, photofield] = Photo(PhotNum, field)
%%Distribute given number of photreceptors across field

photofield=field(:,:,1)*0; %Create field for photoreceptors
[y x z ] = size(field); % get field size

%% initial Distribution
for i=1:PhotNum
   phot(i,1)=fix(rand*y)+1;
   phot(i,2)=fix(rand*x)+1;
   photofield(phot(i,1),phot(i,2))=photofield(phot(i,1),phot(i,2))+1;
end

%% Spread phots evenly
[prY prX]=find(photofield>=0); %make list of positions
prV=prY*0; %make list of values
for r = 1 : 0  %spread 10 time    
    photofield=photofield*0;
    
   for i= 1:size(phot,1) %Run dots to make distance list
    prD=sqrt((prY-phot(i,1)).^2+(prX-phot(i,2)).^2); %make list of distances
    prD(prD==0)=1;  % %remove 0 point of auto repulsion
    prR=1./(prD.^2); % calculate repulsive forces. 
    prV=prV+prR;  %compile distances
   end

   
   for i=1:size(phot,1) %spread phots apart
        pry=prY<phot(i,1)+2 & prY>phot(i,1)-2; %create y list
        prx=prX<phot(i,2)+2 & prX>phot(i,2)-2; %create x list
        prOK=pry & prx; %create combined list
        Options=find(prOK); %list possible new positions
        Best=Options(find(prV(Options)== min(prV(Options)))); %find best new postion
        phot(i,1)=prY(Best);  %assign new position
        phot(i,2)=prX(Best);
        photofield(phot(i,1),phot(i,2))=photofield(phot(i,1),phot(i,2))+1;
   end
   
   image(photofield*10)
   pause(.01)
    
end


%Round terminals
for i = 1:size(phot,1)
    [prY prX]=find(photofield>=0); %make list of positions
    prD=sqrt((prY-phot(i,1)).^2+(prX-phot(i,2)).^2); %make list of distances
    for d=1:2
        Fill=find(prD<d);
        photofield(Fill)=photofield(Fill)+1;
    end
end

photofield(photofield>0)=photofield(photofield>0)+3;

