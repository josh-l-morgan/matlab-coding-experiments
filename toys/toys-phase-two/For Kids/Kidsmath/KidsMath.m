
canSay = {'Hi Odyss', 'What the What', 'Good Bye', 'Honey Badger'}

for i = 1:100000
    pause  
   sayRand  = ceil(length(canSay)*rand) ;
   disp(canSay{sayRand})
   
    
end