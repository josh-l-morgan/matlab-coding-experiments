
T = [5 10]; %thickness
P = .01; % probability of scattering off of nuc
N = [10 3]; % number of nuclei in membrane vs cytosol for thickness 1
E = 10; %number of electrons fired


for i = 1:2
    S(:,i) = N(i) * P * T
end

R = S(:,1)./S(:,1)


e * p