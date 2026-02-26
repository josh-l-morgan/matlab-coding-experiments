function[bug]=eatbug(bug,B,numbug)
%%lager species eat smaller species

for i = 1:numbug
    if bug(i,1,3)==1 & bug(i,1,1)==bug(B,1,1) & bug(i,2,1)==bug(B,2,1)
        bug(B,2,4)=bug(B,2,4)+(bug(i,2,4))/3; % 20%add prey's health to preditor
        bug(i,2,4)=0;
    end
end
