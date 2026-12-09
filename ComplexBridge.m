% Adam Siddiqi, CMOR 220, Fall 2026, Project 5
% ComplexBridge.m
% This project creates bridges with different amounts of sections (1, 2,
% and 3), and adds different weights of cars to the bridges to see how the
% bridge deforms with these different weights (.01 and .05). This is done
% through the use of adjacency matricies, connecting fibers to nodes, and
% calculating changes in distance and updating those distances. Formulas
% are also utilized to calculate things such as the change in distance
% based on a given force, and to find the items in the formula, things like
% the length of a fiber and its strength are accounted for.
% Last modified: October 21, 2026
%% How to make a complex bridge

%% Initializing some data structures

% values we're going to use
for nos=1:3 % number of sections, which goes form 1 to 3. Inputting values for nos 1,2,and 3
num_nodes = 2*nos + 2; % the number of nodes we have based on the nos value
num_fibers = 5*nos + 5; % 2 (left fib) + 5*n (mid fib) + 3 (right fib)
s = 1/sqrt(2); % length of diagonal fibers

% data structures we will initialize
adj = zeros(num_fibers, 2*num_nodes);
xc = zeros(num_fibers, 2);
yc = zeros(num_fibers, 2);
len = ones(num_fibers, 1);

%% Building the left side of the bridge

% Horizontal fiber (1)
adj(1,1) = 1;
xc(1,:) = [0 1];
yc(1,:) = [0 0];

% Diagonal fiber (2)
adj(2, 3:4) = [s s];
xc(2,:) = [0 1];
yc(2,:) = [0 1];
len(2) = 1/s;

%% Building the middle of the bridge

for i = 1:nos
    % Initializing values we will use repeatedly
    fiber = 5*i - 2;
    node_1 = 2*i - 1; node_2 = 2*i; node_3 = 2*i + 1; node_4 = 2*i + 2;

    % Vertical fiber (type 3)
    adj(fiber, 2*node_1 - 1:2*node_1) = [0 -1];
    adj(fiber, 2*node_2 - 1:2*node_2) = [0 1];
    xc(fiber,:) = [i,i];
    yc(fiber,:) = [0,1];

    fiber = fiber + 1;

    % Diagonal going downwards (type 4)
    adj(fiber, 2*node_2 - 1:2*node_2) = [-s s];
    adj(fiber, 2*node_3 - 1:2*node_3) = [s -s];
    xc(fiber,:) = [i, i+1];
    yc(fiber,:) = [1, 0];
    len(fiber) = 1/s;

    fiber = fiber + 1;

    % Horizontal at top (type 5)
    adj(fiber, 2*node_2 - 1:2*node_2) = [-1, 0];
    adj(fiber, 2*node_4 - 1:2*node_4) = [1, 0];
    xc(fiber,:) = [i, i+1];
    yc(fiber,:) = [1, 1];

    fiber = fiber + 1;

    % Diagonal going upwards (type 6)
    adj(fiber, 2*node_1 - 1:2*node_1) = [-s, -s];
    adj(fiber, 2*node_4 - 1:2*node_4) = [s, s];
    xc(fiber,:) = [i, i+1];
    yc(fiber,:) = [0, 1];
    len(fiber) = 1/s;

    fiber = fiber + 1;

    % Horizontal at bottom (type 7)
    adj(fiber, 2*node_1 - 1:2*node_1) = [-1, 0];
    adj(fiber, 2*node_3 - 1:2*node_3) = [1, 0];
    xc(fiber,:) = [i, i+1];
    yc(fiber,:) = [0, 0];
end

%% Building the right side of the bridge

% Vertical (type 8)
adj(end-2, end-3:end-2) = [0,-1];
adj(end-2, end-1:end) = [0,1];
xc(end-2, :) = [nos + 1, nos + 1];
yc(end-2, :) = [0, 1];

% Diagonal (type 9)
adj(end-1, end-1:end) = [-s,s];
xc(end-1, :) = [nos + 1, nos + 2];
yc(end-1, :) = [1, 0];
len(end-1) = 1/s;

% Horizontal (type 10)
adj(end, end-3:end-2) = [-1,0];
xc(end, :) = [nos + 1, nos + 2];
yc(end, :) = [0, 0];

%% Plotting the bridge
% Plotting
figure; hold on; grid on;
% Filling in so the bridge can have land on each side to look like a bridge
fill([-1 0 1 -1], [0 0 -1 -1], 'b');
fill(nos + 2 + [1 0 -1 1], [0 0 -1 -1], 'b');
% For loop that plots each plot. Output are non-deformed bridge for nos
% 1,2, and 3
for i = 1:size(xc,1)
    plot(xc(i,:), yc(i,:), "b");
end
% Initializing 2 variables as 0 so the title works properly
work = 0
car_weight = 0
% Title
title(nos + " Section Bridge When Car Weight " + car_weight + " Units " + "(Work = " + work + ")")
figure; grid on; hold on;
% Plotting the spy of the bridge. Output is the adjacency matrix graphed.
% Looks like a bridge visually by the plots.
spy(adj)
% Adding a title and labels
title(nos + " Section Bridge Adjacency Matrix Spy")
xlabel("Non-zero Matrix Columns")
ylabel("Non-zero Matrix Rows")

%% Deforming the bridge

% For loop that repeats for 2 car weights: .01 and .05 both are inputs as
% the downward forces on the nodes.
for car_weight = [.01 .05]
% Creates a vector F of length of 2 times the amount of nodes because of
% the x and y coordinate and makes all entries 0
F = zeros(2*num_nodes, 1);
% Starting at the second entry, and every 4th entry after will have a force
% of the negative car weight, which will bring the nodes down because of
% the downward force
F(2:4:end) = -car_weight;
% Making the array of stiffness
K = eye(length(len))./len;
% Calculating displacement of the nodes based on a given formula, which
% requires matrix multiplication
displacement = (transpose(adj) * K * adj) \ F;
% Calculating the amount of work done on the bridge, using its formula.
% Output.
work = displacement'*F
% After displacements are calculated from the formula, extract every other
% entry into dx and the other entries into dy to store the displacement of
% each of the nodes in the x direction and y direction, respectively based
% on the displacement matrix
dx = displacement(1:2:end);
dy = displacement(2:2:end);
% create 2 vectors, dxc and dyc that is filled with 0's that is the size
% of how many coordinates there are
dxc = zeros(size(xc));
dyc = zeros(size(yc));

%% Building the Left Side

% Fiber 1 - Horizontal Fiber
    % Modify Adj matrix
    adj(1,1:2) = [1 0];
    % Add coordinates in xc and yc
    xc(1,:) = [0 1];
    yc(1,:) = [0 0];
    dxc(1,:) = xc(1,:) + [0, dx(1)];
    dyc(1,:) = yc(1,:) + [0, dy(1)];

% Fiber 2 - Diagonal Fiber
    % Modify Adj matrix
    adj(2,3:4) = [s s];
    % Add coordinates in xc and yc
    xc(2,:) = [0 1];
    yc(2,:) = [0 1];
    dxc(2,:) = xc(2,:) + [0, dx(2)];
    dyc(2,:) = yc(2,:) + [0, dy(2)];
    % Change length if needed
    len(2) = 1/s;

%% Building the Inner Sections

for i = 1:nos
    % fiber #
    fib = 5*i - 2;
    % Placements in adjacency matrix
    N1 = 4*i - 3; N2 = 4*i - 1; N3 = 4*i + 1; N4 = 4*i + 3;
    % Redefining nodes 1-4 from earlier (line 46) - placement of nodes
    n1 = 2*i - 1; n2 = 2*i; n3 = 2*i+1; n4 = 2*i+2 ;

    % Fiber 3 - Vertical Fiber (Type 3)
        % Modify Adj Matrix
        adj(fib,N1:N1+1) = [0 -1];
        adj(fib,N2:N2+1) = [0 1];
        % Add coordinates in xc and yc
        xc(fib,:) = [i i];
        yc(fib,:) = [0 1];
        dxc(fib,:) = xc(fib,:) + [dx(n1), dx(n2)];
        dyc(fib,:) = yc(fib,:) + [dy(n1), dy(n2)];
% Adding 1 to fiber every time to update fiber
fib = fib + 1;
    % Fiber 4 - Diagonal Going Downwards (Type 4)
        % Modify Adj Matrix
        adj(fib,N2:N2+1) = [-s s];
        adj(fib,N3:N3+1) = [s -s];
        % Add coordinates in xc and yc
        xc(fib,:) = [i i+1];
        yc(fib,:) = [1 0];
        dxc(fib,:) = xc(fib,:) + [dx(n2), dx(n3)];
        dyc(fib,:) = yc(fib,:) + [dy(n2), dy(n3)];
        % Change length if needed
        len(fib) = 1/s;
fib = fib + 1;
    % Fiber 5 - Upper Horizontal Fiber (Type 5)
        % Modify Adj Matrix
        adj(fib,N2:N2+1) = [-1 0];
        adj(fib,N4:N4+1) = [1 0];
        % Add coordinates in xc and yc
        xc(fib,:) = [i i+1];
        yc(fib,:) = [1 1];
        dxc(fib,:) = xc(fib,:) + [dx(n2), dx(n4)];
        dyc(fib,:) = yc(fib,:) + [dy(n2), dy(n4)];
fib = fib + 1;
    % Fiber 6 - Diagonal Going Upwards (Type 6)
        % Modify Adj Matrix
        adj(fib,N1:N1+1) = [-s -s];
        adj(fib,N4:N4+1) = [s s];
        % Add coordinates in xc and yc
        xc(fib,:) = [i i+1];
        yc(fib,:) = [0 1];
        dxc(fib,:) = xc(fib,:) + [dx(n1), dx(n4)];
        dyc(fib,:) = yc(fib,:) + [dy(n1), dy(n4)];
        % Change length if needed
        len(fib) = 1/s;
fib = fib + 1;
    % Fiber 7 - Lower Horizontal Fiber (Type 7)
        % Modify Adj Matrix
        adj(fib,N1:N1+1) = [-1 0];
        adj(fib,N3:N3+1) = [1 0];
        % Add coordinates in xc and yc
        xc(fib,:) = [i i+1];
        yc(fib,:) = [0 0];
        dxc(fib,:) = xc(fib,:) + [dx(n1), dx(n3)];
        dyc(fib,:) = yc(fib,:) + [dy(n1), dy(n3)];

end        
%% Building the Right Side
% Creating a bottom variable that looks at the second to last node, and the
% top node that represents the top node
btm = num_nodes-1; top = num_nodes;

% Fiber Type 8 - Vertical Fiber
    % Modify Adj matrix
    adj(end-2,end-3:end-2) = [0 -1];
    adj(end-2,end-1:end) = [0 1];
    % Add coordinates in xc and yc
    xc(end-2,:) = [nos+1,nos+1];
    yc(end-2,:) = [0, 1];
    dxc(end-2,:) = xc(end-2,:) + [dx(btm), dx(top)];
    dyc(end-2,:) = yc(end-2,:) + [dy(btm), dy(top)];

% Fiber Type 9 - Diagonal Fiber
    % Modify Adj matrix
    adj(end-1,end-1:end) = [-s s];
    % Add coordinates in xc and yc
    xc(end-1,:) = [nos+1,nos+2];
    yc(end-1,:) = [1,0];
    dxc(end-1,:) = xc(end-1,:) + [dx(top), 0];
    dyc(end-1,:) = yc(end-1,:) + [dy(top), 0];
    % Change length if needed
    len(end-1) = 1/s;

% Fiber Type 10 - Horizontal Fiber
    % Modify Adj matrix
    adj(end,end-3:end-2) = [-1 0];
    % Add coordinates in xc and yc
    xc(end,:) = [nos+1,nos+2];
    yc(end,:) = [0,0];
    dxc(end,:) = xc(end,:) + [dx(btm), 0];
    dyc(end,:) = yc(end,:) + [dy(btm), 0];
    %% Plotting the deformed bridge
    figure; hold on; grid on;
% Filling in so the bridge can have land on each side to look like a bridge    
    fill([-1 0 1 -1], [0 0 -1 -1], 'b');
    fill(nos + 2 + [1 0 -1 1], [0 0 -1 -1], 'b');
    % For loop that plots the deformed bridge for weights .01 and .05.
    % Output is a plot of bridges that have nos 1,2, or 3, and are either
    % deformed from a force of .01 or .05
    for k = 1:size(xc,1)
        plot(dxc(k,:), dyc(k,:), 'r-');
    end
    % Title
    title(nos + " Section Bridge When Car Weight " + car_weight + " Units " + "(Work = " + work + ")")
    end

end

% Displaying the adjacency matrix
disp(adj)

% 1. I would say nos 6 is the highest length where the bridge is considered
% safe with a car of .01 units of weight because when the length of the
% bridge is nos 7 or more, the bridge starts to take on a parabolic shape
% and it becomes more difficult to go across or "up" the bridge as a car is
% not meant to go across a bridge in a parabolic shape, so nos 6 should be
% the maximum length since it hasn't taken on that full "parabolic shape"

% 2. I would say nos 2 is the highest length where the bridge is considered
% safe with a car of .05 units of weight because when the length of the
% bridge is nos 3 or more, the bridge starts to take on a parabolic shape
% and it becomes more difficult to go across or "up" the bridge as a car is
% not meant to go across a bridge in a parabolic shape, so nos 2 should be
% the maximum length since it hasn't taken on that full "parabolic shape"

% 3. The spy plot shows which fibers hold onto which specific nodes. The
% dots are able to show which fibers opposes which movements to keep the
% bridge rigid and the shape shows how each node is specifically held by
% its neighbors which shows how the weight is passed around the bridge. The
% specific dots are specific fibers that are attatched to a node vertically
% or horizontally.

% 4. When nos increases, something I instantly notice is that the bridge
% sags a lot further downwards, especially at really high nos values
% (7,8,9). When looking at the differences in bridges at the same nos but
% different weights, it is evident that the bridge experiencing the .05
% weight sags down farther than the bridge at .01, so as nos increases, the
% sag for the bridges with weight .05 experience more sag than the .01. As
% nos increases, the spy pattern actually repeats its structure and doesn't
% change, so it shows how the fibers are connected to the nodes for any
% nos.