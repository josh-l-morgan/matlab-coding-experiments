P(1) = load('C:\Documents and Settings\us\My Documents\matlab\TheField\classBP\wasp.mat');
P(2) = load('C:\Documents and Settings\us\My Documents\matlab\TheField\classBP\Scolopendra.mat');

%% Define Positions
pos(1,:) = [ 0 0 0];
pos(2,:) = [ 1 1 0];


%% Set up stats
alert(1) = 0;
alert(2) = 1;

%% Set up Stats
%%Attack types 1 = capture, 2 = crush, 3 = strike;


for p = 1:2
    P(p).sT.intact = ones(length(P(p).bP.bodyParts));  %% Create status
    P(p).sT.free = ones(length(P(p).bP.bodyParts)); %%
    P(p).sT.attackType = ones(size(P(p).atts.attack,1));
    attack{p} = P(p).atts.attack;
end

%% Order attacks by range
for p = 1:2
    
    
end




