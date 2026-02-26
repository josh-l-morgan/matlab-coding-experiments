%create 2d space compeating blobs
%each blob can extend into empty space or into junction between other blobs. 
%WSWG (what you see is what you get) organization of info


'start'
clear all

colormap colorcube

fsize=100;
field=single(zeros(fsize));
blob=field*0;
blobn=40;

%make an adjacent pixel screen
screen=[0 1 0; 1 1 1; 0 1 0];

%initiate blobs
for i=1:blobn
    field(fix(rand*fsize)+1,fix(rand*fsize)+1)=i;
end


while 1==1 %run continuously


%run blobs
for i=1:blobn
    blob=single(field==i);
    %blobp=single(bwperim(blob)); %find edge
    near=conv2(blob,screen,'same'); %identify all nearby pix
    [y,x]=find(near>0 & field==0);s=size(y,1);
    if isempty(y)==0 %if there is a result
        pick=fix(rand*s)+1; %pick a growth point
        field(y(pick),x(pick))=i;
    end
 end




%% kill edges
field(1:fsize,1)=58;field(1:fsize,fsize)=58;
field(1,1:fsize)=58;field(fsize,1:fsize)=58;

%display
fieldD=field;
fieldD(fieldD==0)=57;
image(fieldD);pause(.01)

end %run continuously


'stop'