price = [ 9.57 12.57 15.57 18.57];
diameter = [10 12 14 16];

totalArea = pi * (diameter/2) .^2;
toppings = pi * (diameter/2 - 1) .^2;
crust = totalArea - toppings;

crustPrice = price./crust
toppingsPrice = price./toppings
totalPrice = price./totalArea
