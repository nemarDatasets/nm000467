%% create volume conduction head models: 3d masks to analyze in seg3d and hexa mesh (3,4 and 5 compartments)
clear
clc
close all
%% define path variables 
path2fieldtrip = 'path2fieldtrip';
path2repo = 'path2repo_validationSeeg';
path2scripts_matlab = [path2repo,'/scripts_matlab'];
path2output_seg3d = [path2repo,'/output_seg3d'];
path2data = [path2repo,'/data/'];
path2functions_matlab = [path2repo,'/functions'];

%% set/add the paths
cd(path2scripts_matlab)
addpath(path2fieldtrip)
ft_defaults;

%%
subID = {'subj0','subj3','subj4'};
%% select the subject
s=1;
disp(['analysis for ',subID{s}, ', with id= ',num2str(s)])
%% CT %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

path2ct =  [path2data, subID{s},'/anat/', subID{s},'_ct.nii'];
ct = ft_read_mri(path2ct);

%% 1.1: extract skull from ct
V= ct.anatomy;

sksk = V >= 128;

CC = bwconncomp(sksk);

numPixels = cellfun(@numel,CC.PixelIdxList);

[a,b] = max(numPixels);

c = zeros(size(V));
c(CC.PixelIdxList{b}) = 1;
volumeViewer(c)

skull_matlab = logical(c);

%% MRI %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

path2mri =  [path2data, subID{s},'/anat/', subID{s},'_mri.nii'];
mri = ft_read_mri(path2mri);

%% 1.2: segment MRI with spm12

mri_min.coordsys = 'rasi';
cfg           = [];
cfg.output    = {'scalp','skull','csf','gray','white'};
segm_5c = ft_volumesegment(cfg, mri_min); %SPM12


seg_i = ft_datatype_segmentation(segm_5c,'segmentationstyle','indexed');
 
cfg              = [];
cfg.funparameter = 'seg';
cfg.funcolormap  = gray(6); % distinct color per tissue
cfg.location     = 'center';
cfg.atlas        = seg_i;   
ft_sourceplot(cfg, seg_i);
%% 1.3: save all masks and go to seg3d

if s==2
    segm_ft_s3 = segm_5c;
    save segm_ft_s3 segm_ft_s3

    % now I check on seg3d what to do:

    segm_ft_white_s3 = segm_5c.white;
    segm_ft_gray_s3  = segm_5c.gray;
    segm_ft_csf_s3   = segm_5c.csf;
    segm_ct_skull_s3 = skull_matlab;
    segm_ft_scalp_s3 = segm_5c.scalp;
    segm_ft_skull_s3 = segm_5c.skull;

    save segm_ft_white_s3 segm_ft_white_s3
    save segm_ft_gray_s3 segm_ft_gray_s3
    save segm_ft_csf_s3 segm_ft_csf_s3
    save segm_ct_skull_s3 segm_ct_skull_s3
    save segm_ft_scalp_s3 segm_ft_scalp_s3
    save segm_ft_skull_s3 segm_ft_skull_s3

elseif s==3
    segm_ft_s4 = segm_5c;
    save segm_ft_s4 segm_ft_s4

    % now I check on seg3d what to do:

    segm_ft_white_s4 = segm_5c.white;
    segm_ft_gray_s4  = segm_5c.gray;
    segm_ft_csf_s4   = segm_5c.csf;
    segm_ct_skull_s4 = skull_matlab;
    segm_ft_scalp_s4 = segm_5c.scalp;
    segm_ft_skull_s4 = segm_5c.skull;

    save segm_ft_white_s4 segm_ft_white_s4
    save segm_ft_gray_s4 segm_ft_gray_s4
    save segm_ft_csf_s4 segm_ft_csf_s4
    save segm_ct_skull_s4 segm_ct_skull_s4
    save segm_ft_scalp_s4 segm_ft_scalp_s4
    save segm_ft_skull_s4 segm_ft_skull_s4
    
elseif s==1
    
    segm_ft_s0 = segm_5c;
    save segm_ft_s0 segm_ft_s0

    % now I check on seg3d what to do:

    segm_ft_white_s0 = segm_5c.white;
    segm_ft_gray_s0  = segm_5c.gray;
    segm_ft_csf_s0   = segm_5c.csf;
    segm_ct_skull_s0 = skull_matlab;
    segm_ft_scalp_s0 = segm_5c.scalp;
    segm_ft_skull_s0 = segm_5c.skull;

    save segm_ft_white_s0 segm_ft_white_s0
    save segm_ft_gray_s0 segm_ft_gray_s0
    save segm_ft_csf_s0 segm_ft_csf_s0
    save segm_ct_skull_s0 segm_ct_skull_s0
    save segm_ft_scalp_s0 segm_ft_scalp_s0
    save segm_ft_skull_s0 segm_ft_skull_s0
    
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.4: load the seg3d masks (and again ft) and create 5c mesh
% once the masks have been modified in seg3d, merge them in a ft struct 

cd(path2output_matlab)
addpath(path2fieldtrip)
ft_defaults;

%%
for s=1:3
    if s==2

        white_mask  = load([path2output_seg3d,'/white_seg3_s3.mat']);
        gray_mask   = load([path2output_seg3d,'/gray_seg3_s3.mat']);
        csf_mask    = load([path2output_seg3d,'/csf_seg3_s3.mat']);
        skull_mask  = load([path2output_seg3d,'/skull_seg3_s3.mat']);
        scalp_mask  = load([path2output_seg3d,'/scalp_seg3_s3.mat']);
    elseif s==3
        white_mask  = load([path2output_seg3d,'/white_seg3_s4.mat']);
        gray_mask   = load([path2output_seg3d,'/gray_seg3_s4.mat']);
        csf_mask    = load([path2output_seg3d,'/csf_seg3_s4.mat']);
        skull_mask  = load([path2output_seg3d,'/skull_seg3_s4.mat']);
        scalp_mask  = load([path2output_seg3d,'/scalp_seg3_s4.mat']);
    elseif s==1
        white_mask  = load([path2output_seg3d,'/white_seg3_s0.mat']);
        gray_mask   = load([path2output_seg3d,'/gray_seg3_s0.mat']);
        csf_mask    = load([path2output_seg3d,'/csf_seg3_s0.mat']);
        skull_mask  = load([path2output_seg3d,'/skull_seg3_s0.mat']);
        scalp_mask  = load([path2output_seg3d,'/scalp_seg3_s0.mat']);

    end

    %%
    if s==2
        load('segm_ft_s3.mat')
        segm_5c_pp = segm_ft_s3;
    elseif s==3
        load('segm_ft_s4.mat')
        segm_5c_pp = segm_ft_s4;
    elseif s==1
        load('segm_ft_s0.mat')
        segm_5c_pp = segm_ft_s0;
    end

    segm_5c_pp.white = logical(white_mask.scirunnrrd.data);
    segm_5c_pp.gray = logical(gray_mask.scirunnrrd.data);
    segm_5c_pp.csf = logical(csf_mask.scirunnrrd.data);
    segm_5c_pp.skull = logical(skull_mask.scirunnrrd.data);
    segm_5c_pp.scalp = logical(scalp_mask.scirunnrrd.data);

    %% create 5c mesh
    cfg        = [];
    cfg.shift  = 0.3;
    cfg.method = 'hexahedral';
    cfg.resolution = 1; % this is in mm
    mesh_fem = ft_prepare_mesh(cfg,segm_5c_pp);

    % %% write out the msh files for duneuro (msh format)

    addpath(path2functions_matlab) 

    if s==2
        mesh_s3 = mesh_fem;
        save('mesh_s3.mat', 'mesh_s3', '-v7.3')
        meshwriter_msh(mesh_s3.pos,mesh_s3.hex,mesh_s3.tissue,'mesh_5c_s3')
    elseif s==3
        mesh_s4 = mesh_fem;
        save('mesh_s4.mat', 'mesh_s4', '-v7.3')
        meshwriter_msh(mesh_s4.pos,mesh_s4.hex,mesh_s4.tissue,'mesh_5c_s4') 
    elseif s==1
        mesh_s0 = mesh_fem;
        save('mesh_s0.mat', 'mesh_s0', '-v7.3')
        meshwriter_msh(mesh_s0.pos,mesh_s0.hex,mesh_s0.tissue,'mesh_5c_s0')  
    end

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.5: create mesh with less layers (3c and 4c)
for s=1:3

    if s==1
        load mesh_s0.mat
        mesh_s0_4c = mesh_s0;
        mesh_s0_4c.tissuelabel = {'brain','brain','csf','skull', 'scalp'};
        mesh_s0_4c.tissue(mesh_s0_4c.tissue==2,:) = 1;
        save('mesh_s0_4c.mat', 'mesh_s0_4c', '-v7.3')
        meshwriter_msh(mesh_s0_4c.pos,mesh_s0_4c.hex,mesh_s0_4c.tissue,'mesh_4c_s0') 

        mesh_s0_3c = mesh_s0;
        mesh_s0_3c.tissuelabel = {'brain','brain','brain','skull', 'scalp'};
        mesh_s0_3c.tissue(mesh_s0_3c.tissue==2,:) = 1;
        mesh_s0_3c.tissue(mesh_s0_3c.tissue==3,:) = 1;
        save('mesh_s0_3c.mat', 'mesh_s0_3c', '-v7.3')
        meshwriter_msh(mesh_s0_3c.pos,mesh_s0_3c.hex,mesh_s0_3c.tissue,'mesh_3c_s0')     

    elseif s==2
        load mesh_s3.mat
        mesh_s3_4c = mesh_s3;
        mesh_s3_4c.tissuelabel = {'brain','brain','csf','skull', 'scalp'};
        mesh_s3_4c.tissue(mesh_s3_4c.tissue==2,:) = 1;
        save('mesh_s3_4c.mat', 'mesh_s3_4c', '-v7.3')
        meshwriter_msh(mesh_s3_4c.pos,mesh_s3_4c.hex,mesh_s3_4c.tissue,'mesh_4c_s3') 

        mesh_s3_3c = mesh_s3;
        mesh_s3_3c.tissuelabel = {'brain','brain','brain','skull', 'scalp'};
        mesh_s3_3c.tissue(mesh_s3_3c.tissue==2,:) = 1;
        mesh_s3_3c.tissue(mesh_s3_3c.tissue==3,:) = 1;
        save('mesh_s3_3c.mat', 'mesh_s3_3c', '-v7.3')
        meshwriter_msh(mesh_s3_3c.pos,mesh_s3_3c.hex,mesh_s3_3c.tissue,'mesh_3c_s3')
        
    elseif s==3
        load mesh_s4.mat
        mesh_s4_4c = mesh_s4;
        mesh_s4_4c.tissuelabel = {'brain','brain','csf','skull', 'scalp'};
        mesh_s4_4c.tissue(mesh_s4_4c.tissue==2,:) = 1;
        save('mesh_s4_4c.mat', 'mesh_s4_4c', '-v7.3')
        meshwriter_msh(mesh_s4_4c.pos,mesh_s4_4c.hex,mesh_s4_4c.tissue,'mesh_4c_s4') 

        mesh_s4_3c = mesh_s4;
        mesh_s4_3c.tissuelabel = {'brain','brain','brain','skull', 'scalp'};
        mesh_s4_3c.tissue(mesh_s4_3c.tissue==2,:) = 1;
        mesh_s4_3c.tissue(mesh_s4_3c.tissue==3,:) = 1;
        save('mesh_s4_3c.mat', 'mesh_s4_3c', '-v7.3')
        meshwriter_msh(mesh_s4_3c.pos,mesh_s4_3c.hex,mesh_s4_3c.tissue,'mesh_3c_s4')
    end
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.6: extract dipole positions to compute the forward model
addpath(path2functions_matlab) 
extract_dipoles(path2data,path2output_matlab)


