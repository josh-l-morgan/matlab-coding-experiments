'start'
%% node: 1=active, 2=store activity, 3=counter



for rep = 1:1 % repeat program
    

size=50; %set size
threshold=40 %threshod to fire
overshoot=40 %number past threshold for random
fire=10 %number of times firing before refractory
refractory=20
freq=8.5 %frequency of waves (8.5 is standard)
hurry=0;

node=zeros(size,size,4); %start random values

while 1==1 %wave
   

for y=2:size-1
    for x=2:size-1
    node(y,x,3)=node(y,x,3)+1; % add to counter  
    
     %% Spontaneous activity
    node(y,x,2)=node(y,x,2)+rand*freq; %random increase
   
    
    if node(y,x,3)<0 %end activity
        node(y,x,2)=0; %clear inactive
    end
   
    
    %% Wave
    if node(y,x,1) >=threshold %fire
        node(y-1:y+1,x-1:x+1,2)=node(y-1:y+1,x-1:x+1,2)+3; %activate others
    	node(y,x,4)=node(y,x,4)+1; %count number of times firing
        if node(y,x,4)>fire % number of times to fire
            node(y,x,4)=0; % reset fire counter
            node(y,x,3)=-refractory; %refractory period
        end
      end %end fire
    %end wave
    
    node(y,x,2)=node(y,x,2)-5; %constant decrease
    if node(y,x,2)<0
        node(y,x,2)=0;
    end
    end %x
end %y


node(:,:,1)=node(:,:,2); %shift stored to active
dis=(node(:,:,1)>threshold)*100;
colormap bone
image(node(2:size-1,2:size-1,1))
pause(.001)

end % wave
end %rep program


'stop'