'start'
%% node: 1=active, 2=store activity, 3=counter
clf


for rep = 1:1 % repeat program

%% wave settings.
size=10 ; %set size
thresholdR=40 %threshod to fire in retina
thresholdR2=40
overshoot=40 %number past threshold for random
fire=10 %number of times firing before refractory
refractory=20
activate=3
freq=10 %frequency of waves
node=zeros(size,size,4);
dim=1

%% network settings
weights=zeros(size,size,size,size);% create network weights.
out=zeros(size,size); %create output
blur=5; %defines initial blur of weights.
blurslope=.1; %slope of the blur
thresholdT=100 %sufficient Post synaptic to begin reinforcing
thresholdRT=50; %sufficient projection to reinforce
reward1=100; %1/reinforce is the amount of activation added to wieght
learn=2;  %learn=1 is proportional reinforcement
reward2=.1 %amount weight increases in thresholded learning
setweights=1 % setweights =1 means gausian wieghts
sigma=3


%%set initial weights
for x = 2: size-1, for y=2:size-1
if setweights==1
      weights(y,x,:,:)=(1/(sigma*sqrt(2*pi)))*exp(-1*((X-x*ones(size)).^2 + (Y-y*ones(size)).^2)/(2*sigma^2));
else % linar weights
    for xx=2:size-1, for yy=2:size-1
                weights(y,x,yy,xx)=(blur-abs(sqrt((yy-y)^2+(xx-x)^2)))/blur;
                     if weights(y,x,yy,xx)<0 %no negative weights
                        weights(y,x,yy,xx)=0;
                     end
                  weights(y,x,yy,xx)=weights(y,x,yy,xx)*blurslope;%*rand;
 end, end,end
 %normalize
        a=sum(weights(:,:,yy,xx));,b=sum(a); %find sum input
        weights(:,:,yy,xx)=weights(:,:,yy,xx)/(b); %normalize inputs
 end,end %end make wieghts.
%% find weights
num=0;
ysum=zeros((size-2)^2,size);
ysumN=zeros((size-2)^2,2*(size-1));
for x= 2:size-1,for y=2:size-1
        num=num+1;
        ysum=sum(weights(y,x,:,:));
        for i=1:size
            ysumN(num,(1.6*size)/2+1-x+i)=ysum(1,1,1,i);
        end %i normalize
    end,end %end xy
weight=mean(ysumN);
subplot(2,2,3)
plot(weight)


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%begin waving
while 1==1 %wave
for practice=1:10
    for y=2:size-1
    for x=2:size-1
    node(y,x,3)=node(y,x,3)+1; % add to counter

     %% Spontaneous activity
    node(y,x,2)=node(y,x,2)+rand*freq; %random increase

    if node(y,x,3)<0
        node(y,x,2)=0; %clear inactive
    end

    %% Wave
    if node(y,x,1) >=thresholdR %fire
        %node(y,x,2)=60;
        node(y-1:y+1,x-1:x+1,2)=node(y-1:y+1,x-1:x+1,2)+activate; %activate others
    	node(y,x,4)=node(y,x,4)+1; %count number of times firing
        if node(y,x,4)>fire % number of times to fire
            node(y,x,4)=0; % reset fire counter
            node(y,x,3)=-refractory; %refractory period
        end
    end %end fire
    %end wave

    node(y,x,2)=node(y,x,2)-5; %constant decrease
    if node(y,x,2)<0  %0 is lowest point
        node(y,x,2)=0;
    end
    end %x
end %y
node(:,:,1)=node(:,:,2); %update activity

%% find output
out(:,:)=0; %clear output
for x = 2: size-1, for y=2:size-1
    if node(y,x,1)>thresholdR2
        for xx=2:size-1,  for yy=2:size-1
       out(yy,xx)=out(yy,xx)+node(y,x,1)*(weights(y,x,yy,xx))/(blur*blurslope);
end, end,end,end, end

%% learn
for xx = 2: size-1, for yy=2:size-1 %scan output
    if out(yy,xx)>thresholdT %if active
          for x = 2: size-1, for y=2:size-1
             if learn==1
                  weights(y,x,yy,xx)=weights(y,x,yy,xx)+(weights(y,x,yy,xx)*node(y,x,1))/reward1; %reinforce weights
             %add portion of activation from node to weight.
             else %thresholded reward
                 if (weights(y,x,yy,xx)*node(y,x,1))>thresholdRT
                     weights(y,x,yy,xx)=weights(y,x,yy,xx)+reward2;
                 end
             end % learn mode
        end,end %end scan inputs for each output
            a=sum(weights(:,:,yy,xx));,b=sum(a); %find sum input
            weights(:,:,yy,xx)=weights(:,:,yy,xx)/(b/5); %normalize inputs
        end %if active
end, end %scan output


colormap bone
subplot(2,2,1)
image((node(2:size-1,2:size-1,1))/dim)
subplot(2,2,2)
image((out(2:size-1,2:size-1))/dim)
pause(.00001)

end %practice

%% find weights
num=0;
ysum=zeros((size-2)^2,size);
ysumN=zeros((size-2)^2,2*(size-1));
for x= 2:size-1,for y=2:size-1
        num=num+1;
        ysum=sum(weights(y,x,:,:));
        for i=1:size
            ysumN(num,(1.6*size)/2+1-x+i)=ysum(1,1,1,i);
        end %i normalize
    end,end %end xy
weight=mean(ysumN);
subplot(2,2,4)
plot(weight)

end %tic wave
end %rep program


'stop'


