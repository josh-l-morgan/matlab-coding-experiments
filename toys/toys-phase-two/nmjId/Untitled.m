colormap gray(256)
subplot(1,1,1)
clear all

%% Starting Variables
NumAx = 10 ; % number of axons
StartCov = .9 ;  % Starting proportion innervated
Pchange = .001 ; % proportion of occupancy change each round
NumMus = 50 ; % Number of muscle fibers
PunishOccupation = 1; % Normalize output by summing all of an axons occupation
RewardOccupation = 0; % Scale reward according to amount of occupation.

%% Set up connectivity matrix
Con = rand(NumMus,NumAx); % Make connectivity matrix
Con = (Con <= StartCov) .* Con ; % Threshold by starting innervation
for i = 1:size(Con,1)       % Normalize to percent occupation
    Con(i,:)=Con(i,:)/sum(Con(i,:));
end
image(Con*256),pause(.01)

StartCon=Con;

%% Run Compatition
r =0;
while sum(~(sum(Con>0,2)==1))>0
    r = r+1;
    %%find relative output of each terminal
    if PunishOccupation
        Tot = Con;
    else
        Tot = Con>0;
    end
    if RewardOccupation
        Present=Con;
    else
        Present=Con>0;
    end

    for i = 1: size(Con,2)
        Comp(:,i)=Present(:,i)/sum(Tot(:,i)); %determine competative feedback
    end


    %%reward and punnish
    Con = Con - Pchange; %% Punish
    Con(Con<0)=0;
    for i = 1 : size(Con,1)
        Con(i,:) = Con(i,:) + (Comp(i,:)/sum(Comp(i,:))) * (1-sum(Con(i,:)));  %% Add according to feedback
    end

    if mod(r,10)==0
        image(Con*(256/max(Con(:)))),pause(.01)
    end

end

StopCon=Con;

subplot(1,2,1)
image(StartCon*256)
subplot(1,2,2)
image(StopCon*256)
pause(.01)


sum(Con,1) %Show divergence

