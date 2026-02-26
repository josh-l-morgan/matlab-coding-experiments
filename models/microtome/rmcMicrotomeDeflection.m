

arc2 = (7.8-4.9+16.37)/2
arc1 = (6.2 -4.8 + 16.37)/2
radDif = 62.5

%%% sin(ang) = arc1/rad1;
%%% sin(ang) = arc2/(rad1+radDif);



%testAng(0:.01:10);
testRad = [100:1:2000];


guessAng1 = testRad *0;
guessAng2 = testRad * 0;
for r = 1:length(testRad)
    rad1 = testRad(r);
    guessAng1(r) =  asin(arc1/rad1);
    guessAng2(r) = asin(arc2/(rad1+arcDif));
    
end
plot(testRad,guessAng1,'r')
hold on
plot(testRad,guessAng2,'b')
hold off

difAng = abs(guessAng2-guessAng1);

bestRad = find(difAng == min(difAng),1);

realAng = guessAng1(bestRad)
realRad = testRad(bestRad)

sprintf('degree arc = %0.03f',rad2deg(realAng)*2)


%%



vertDeflect = arc1/2;

%%% cos(realAng) = shorten/realRad;

forwardDeflect = realRad - (cos(realAng)* realRad)
vertDeflect = sin(realAng)* realRad


















