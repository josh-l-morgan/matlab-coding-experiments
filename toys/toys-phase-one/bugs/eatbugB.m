function[bug]=eatbug(bug,B,numbug)
%%lager species eat smaller species

for i = 1:numbug
    if bug(1,5,i)==1 & bug(1,1,i)==bug(1,1,B) & bug(2,1,i)==bug(2,1,B)
        bug(2,3,B)=bug(2,3,B)+(bug(2,3,i))/3; % 20%add prey's health to preditor
        bug(2,3,i)=0;
    end
end
