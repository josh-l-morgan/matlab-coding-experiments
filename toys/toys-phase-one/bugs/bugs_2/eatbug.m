function[bug,killer]=eatbug(bug,B,numbug,killer)
%%lager species eat smaller species

dif=0;

for i = 1:numbug
    if bug(i,1,1)==bug(B,1,1) & bug(i,2,1)==bug(B,2,1) %if positions are the same 
        if bug(i,1,3)==1 %if bug is prey 
            bug(B,2,4)=bug(B,2,4)+(bug(i,2,4))/2; % 20%add prey's health to preditor
            bug(i,2,4)=0;
        elseif bug(B,2,4) > bug(i,2,4) %if weaker conspecific
            for p = 2:4 %find difference
                dif=dif+abs(bug(B,p,8)-bug(i,p,8));
            end %end find difference
            if dif>bug(B,1,8) %eat not family
                bug(B,2,4)=bug(B,2,4)+(bug(i,2,4))/2; % 20%add prey's health to preditor
                bug(i,2,4)=0; 
                killer=killer+1;
            end %end eat not family
        end %end eat conspecific
    end %end position
end %end check all bugs
