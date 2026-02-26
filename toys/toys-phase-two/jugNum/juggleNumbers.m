
reps = 1000000;
n = 15;
jugNum = ones(1,n);
jumpProp = n:-1:1;
jugList = [1:n];
sumNum = sum(jugNum);

sumJug = jugNum*0;

for r = 1:reps
    source = ceil(rand*n);
    targ = ceil(rand*n);
    
    
    
%     frac = source/n;
%     lift = jugNum(source) * frac;
%     jugNum(source) = jugNum(source) - lift;
%     jugNum(targ) = jugNum(targ) + lift;
%     sumJug = sumJug*.99 + jugNum;
    
    
    frac = source/jumpProp(n);
    lift = jugNum(source) * frac;
    jugNum(source) = jugNum(source) - lift;
    jugNum(targ) = jugNum(targ) + lift;
    sumJug = sumJug*.99 + jugNum;
    
    
    
    
    
    
    
    
    
    
    bar(jugList,jugNum)
    hold on
    plot(jugList,sumJug * sumNum/sum(sumJug),'r','LineWidth',3)
    ylim([0 sumNum/2]);
    hold off
    pause(.01)
    
    
end

