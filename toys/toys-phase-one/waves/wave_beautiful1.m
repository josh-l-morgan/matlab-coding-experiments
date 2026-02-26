'start'
%% node: 1=active, 2=store activity, 3=counter



for rep = 1:1 % repeat program
    
colormap hot
size=50; %set size
node=zeros(size,size,4); %make nodes
node(y,x,2)=node(y,x,2)+rand*100; %start random values

for tic=1:30000 %wave
   

for y=2:size-1
    for x=2:size-1
    node(y,x,3)=node(y,x,3)+1; % add to counter   
    node(y,x,2)=node(y,x,2)+rand*5; %random increase
    
    if node(y,x,1) >=50 %fire
        node(y-1:y+1,x-1:x+1,2)=node(y-1:y+1,x-1:x+1,2)+10; %activate others
    	node(y,x,4)=node(y,x,4)+1; %count number of times firing
        if node(y,x,4)>5 % number of times to fire
            node(y,x,4)=0; % reset fire counter
            node(y,x,3)=-20; %refractory period
        end
    end %end fire
    if node(y,x,3)<0 %end activity
        node(y,x,2)=0; %clear inactive
    end
    
    end %x
end %y
node(:,:,1)=node(:,:,2); %shift stored to active
image(node(:,:,1))
pause(.001)

end %tic wave
end %rep program


'stop'