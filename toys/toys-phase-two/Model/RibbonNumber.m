
numCheck = 5;
for r = 1 : numCheck
numRib = r * 50
numPos = 100;

HisAll = [0 0 0 0 0 0 0];
for i = 1: 1000
Dis = rand(numRib,1) *numPos;
His = hist(Dis,.5:1:numPos - .5);
His2 = hist(His,0:1:6);

HisAll = HisAll + His2;
end

HisAll = HisAll/sum(HisAll);
subplot(numCheck,1,r)
bar([0:6],HisAll), 
XLim([-1,7]); YLim([0, 1]);
text(5,.7,num2str(numRib/numPos));
pause(.01)
end