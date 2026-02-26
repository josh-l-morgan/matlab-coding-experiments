function[bugout]=replicate(bugin)
%replicates

[a,reg,c]=size(bugin);
bugout=bugin;

bugout(1,2,1)=fix(rand*3)-1; %set direction
bugout(2,2,1)=fix(rand*3)-1;

for evo =3:reg-1
    mutate=fix(rand*100); %mutate patience
    if mutate >60
        bugout(1,evo,1)=bugin(1,evo,1)+ bugin(1,evo,1)/10 - (bugin(1,evo,1)/20)*rand;
    elseif mutate<5
        bugout(1,evo,1)=bugin(1,evo,1)*(9*rand+1);
    elseif mutate<10 
        bugout(1,evo,1)=bugin(1,evo,1)*rand;
    end
end


    
