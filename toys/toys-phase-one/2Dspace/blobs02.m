%create 2d space compeating blobs
%each blob can extend into empty space or into junction between other blobs. 
%WSWG (what you see is what you get) organization of info


'start'

colormap colorcube

clear all
fsize=100;
field=single(zeros(fsize));
fieldD2=field*0; fieldD=field*0;
blob=field*0;
blobn=40;

%make an adjacent pixel screen
screen=[0 1 0; 1 1 1; 0 1 0];

%initiate blobs
for i=1:blobn
    field(fix(rand*fsize)+1,fix(rand*fsize)+1)=i;
end
%}

while 1==1 %run continuously

%make perimeter map
perim=field*0;
for i=1:blobn
    perim=perim+single(bwperim(field==i)); %find edge
end


%run blobs
for i=1:blobn
    blob=single(field==i);
    
    near=conv2(blob,screen,'same'); %identify all nearby pix
    [y,x]=find(near>0 & field==0);s=size(y,1);
    if isempty(y)==0 %if there is a result
        pick=fix(rand*s)+1; %pick a growth point
        field(y(pick),x(pick))=i;
    else % go to edges
        blobm=single(field==i);
        perim2=single(perim-blobm);
        gap=conv2(perim2,screen,'same'); %weight edges
        gap=gap>3; %edge threshold
        subplot(1,2,1)
        %image(gap*100),pause(1)
        [y,x]=find(near>0 & gap>0);s=size(y,1); %if nearby gap
             if isempty(y)==0 %if there is a result
                pick=fix(rand*s)+1; %pick a growth point
                field(y(pick),x(pick))=i;   
             end
    end %if result of available space
 end




%% kill edges
field(1:fsize,1)=58;field(1:fsize,fsize)=58;
field(1,1:fsize)=58;field(fsize,1:fsize)=58;

%display
fieldD=field;
if fieldD==fieldD2,break,end;  %if no change, stop
fieldD2=fieldD;
fieldD(fieldD==0)=57;
subplot(1,2,2)
image(fieldD);pause(.01)

end %run continuously


'stop'