
tuneWidth = 0.3

aBin = 0:.01:pi;
aL = length(aBin);
exNum = 1000;

exRF = zeros(exNum,aL);

for i = 1:exNum
    ori = rand * pi;
    oriB = ori * aL/pi;
    tune = tuneWidth * aL/pi;
    
    rf = zeros(1,aL);
    for s = 1: 1000
       rPos = fix(mod(randn * tune + oriB,aL))+1;
       rf(rPos) = rf(rPos) + 1; 
    end
    %bar(rf),pause(.1)    
    exRF(i,:) = rf;   
    
end
colormap gray(256)
image(exRF * 255/max(exRF(:)))

%% inhib

conV = [100 10 3]; %convergences
typeNum = length(conV); 
inhNum = 100;
inhRF = zeros(typeNum,inhNum,aL);

for t = 1:typeNum
   for  i = 1: inhNum
       samp = fix(rand(1,conV(t)) * exNum) + 1;
       inhRF(t,i,:) = sum(exRF(samp,:),1);
   end
end

%% display

atNum = typeNum + 1;
sampNum = 5;

for s = 1:sampNum
subplot(sampNum,atNum,atNum * (s-1)+1)
targ = fix(rand * exNum) + 1;
bar(exRF(targ,:));
end

for t = 1:typeNum
    for s = 1:sampNum
        subplot(sampNum,atNum,atNum * (s-1) + t+1)
        targ = fix(rand * inhNum)+1;
        bar(squeeze(inhRF(t,targ,:)))
    end
end

