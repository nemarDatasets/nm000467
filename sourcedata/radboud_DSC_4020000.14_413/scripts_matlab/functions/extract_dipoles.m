function extract_dipoles(path2bids,path2output_matlab)
% identify the positions of the dipoles to use in the forward simulations

%%
subID = {'subj0','subj3','subj4'};

%% select the subject
for s=1:3
disp(['analysis for ',subID{s}, ', with id= ',num2str(s)])
%% load the events: i need ancath label start, time start, time stop

fid = fopen([path2bids, subID{s},'/ieeg/', subID{s},'_events.tsv']);
C = textscan(fid, '%f %f %s %s', 'HeaderLines', 1);
fclose(fid);

labelStart = C{3};
labelStop = C{4};

% timeStart = C{1};
% timeStop = C{1}+C{2}-1;

%% load the electrodes: i need elec.elecpos and elec.label

fid = fopen([path2bids, subID{s},'/ieeg/', subID{s},'_electrodes.tsv']);
E = textscan(fid, '%s %f %f %f %s %s %s', 'HeaderLines', 1);
fclose(fid);

elecpos = [E{2:4}];
eleclabel = E{1};

%% extract the dipole positions
% midpoint between anode and cathode per trial (elec positions are needed first)

dipole_pos = zeros(numel(labelStart),3);
dipole_ori = zeros(numel(labelStart),3);
dipole_label = cell(numel(labelStart),1);

if s==3
    numDip = 17;
else
    numDip = numel(labelStart);
end
      
            
for an = 1:numDip
    an_ch = labelStart(an);
    cat_ch = labelStop(an);
    
    an_pos   = elecpos(strcmp(an_ch, eleclabel), :);
    cat_pos =  elecpos(strcmp(cat_ch, eleclabel), :);%elecpos(find(strcmp(an_ch, eleclabel))+1, :); %if they are not contiguous

    dipole_pos(an,:) = (an_pos + cat_pos)./2;
        
    dd = an_pos - cat_pos; %NB!!!
    nn = sqrt(sum(dd.^2,2)); % it should be 3.5 by construction
    dipole_ori(an,:) = dd./[nn nn nn]; 
    
    help_label = strcat(labelStart(an),'-');
    dipole_label(an) = strcat(help_label,labelStop(an));

end

%%

if s==3
    dipole_pos_s4 = dipole_pos(1:17,:);
    save([path2output_matlab,'/dipole_pos_s4'])

    dipole_ori_s4 = dipole_ori(1:17,:);
    save([path2output_matlab,'/dipole_ori_s4'])
    
    dipole_label_s4 = dipole_label(1:17);
    save([path2output_matlab,'/dipole_label_s4'])
    
    
elseif s==2
    dipole_pos_s3 = dipole_pos;
    save([path2output_matlab,'/dipole_pos_s3'])

    dipole_ori_s3 = dipole_ori;
    save([path2output_matlab,'/dipole_ori_s3'])
    
    dipole_label_s3 = dipole_label;
    save([path2output_matlab,'/dipole_label_s3'])
        
elseif s==1
    dipole_pos_s0 = dipole_pos;
    save([path2output_matlab,'/dipole_pos_s0'])
    
    dipole_ori_s0 = dipole_ori;
    save([path2output_matlab,'/dipole_ori_s0'])
    
    dipole_label_s0 = dipole_label;
    save([path2output_matlab,'/dipole_label_s0'])
end
end
end
