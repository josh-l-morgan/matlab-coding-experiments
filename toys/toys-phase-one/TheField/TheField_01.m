%% The Field is a arthropod combat game.  The matlab version is designed to
%%to test the rules for what would eventually be a first person RPG. 

%% Initiate field
fSize = 200;
field = zeros(fSize,fSize,3);  % Display of the world

fSound = zeros(fSize,fSize,3,3); % Map of sounds (amplitude, pitch, direction,3 loudest sounds)
fSmell = zeros(fSize,fSize,3,3); % Map of smell (amplitude, type, direction, 3 strongest smells)
fShape = zeros(fSize,fSize,3,3); % Map of objects( 


%% Initiate bugs
bNum = 100;
bPos = rand(bNum,3) * fSize;
bHealth = zeros(bNum,2); % list of energy (1) and fat (2) for each bug
bAtt = cell(bNum,1); % each cell contains attribute list for each bug
[attList attExplanation] = getAttStrings; % list of strings designating each attribute. 


%% 
