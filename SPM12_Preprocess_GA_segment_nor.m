function SPM12_Preprocess_GA_segment_nor(varargin)
% Input Format: SPM8_Preprocess_Full(T1FileDir,EPIFileDir)
% T1FileDir can be either the director to the T1 image file  or 
% the director to the folder which contains T1 image.
% addpath(genpath('/autofs/space/maki6_001/users/yitien/toolbox_yitien'))
addpath('L:\SPM_scripts')

%     AnatFile = cellstr(ls('*.dcm'));
%     if isempty(AnatFile{1})
%         AnatFile = cellstr(ls('*.IMA'));
%     end
%     cd(CurrentDir)
%     EPIFileDir = varargin{2};


% Create spm job files for preprocessing single subject's fMRI data

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% experiment-specific parameters
batchdir = 'L:\SPM12_batch';
atlas_path = 'L:\atlas\resliced_atlas\'; %%%%%%%%%%%%%%%%%%%%%%%%%
% spm_path = 'C:\Program Files\MATLAB\spm12';
spm_path = 'D:\work\spm12';
% spm_path = 'C:/toolbox/spm8/spm8';
% End of configuration section
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% addpath(spm_path); % comment to run in compiled spm8
spm('defaults', 'FMRI');
spm_jobman('initcfg');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%


crn = 1;

CurrentDir = pwd;
cd(varargin{1})
AnatFile = cellstr(ls('o*nii'));
types = 0;
if isempty(AnatFile{1}) %%for DTI seg
    AnatFile = cellstr(ls('b0toMNIlin.nii'));
end
if isempty(AnatFile{1})
    AnatFile = cellstr(ls('z2*.nii'));
    types = 1;
%     temp = MRIread(AnatFile{1});
%     temp.vol = 1000*(temp.vol-200)/(2000-200);
%     temp.vol(temp.vol<0)=0;
%     temp.vol(temp.vol>1000)=1000;
%     MRIwrite(temp,[AnatFile{1}(1:end-4) '_corr.nii']);
%     AnatFile = cellstr(ls('z2*_corr.nii'));
end
% if isempty(AnatFile{1})
%     AnatFile = cellstr(ls('2*_restore.nii.gz'));
%     if ~isempty(AnatFile{1})
%         gunzip(AnatFile{1});
%         AnatFile = cellstr(ls('2*restore.nii'));
%     end
%     temp = MRIread(AnatFile{1});
%     temp.vol = 100*(temp.vol-250)/(700-250);
%     temp.vol(temp.vol<0)=0;
%     temp.vol(temp.vol>100)=100;
%     MRIwrite(temp,[AnatFile{1}(1:end-4) '_corr.nii']);
%     AnatFile = cellstr(ls('2*_corr.nii'));
% end
% if isempty(AnatFile{1})
%     AnatFile = cellstr(ls('2*_corr.nii'));
% end
% if isempty(AnatFile{1})
%     AnatFile = cellstr(ls('2*restore.nii'));
% end
% if isempty(AnatFile{1})
%     AnatFile = cellstr(ls('2*restore.nii.gz'));
%     if ~isempty(AnatFile{1})
%         gunzip(AnatFile{1});
%         AnatFile = cellstr(ls('2*restore.nii'));
%     end
% end
if isempty(AnatFile{1})
    AnatFile = cellstr(ls('2*.nii'));
%     temp = MRIread(AnatFile{1});
%     temp.vol = 100*(temp.vol-500)/(2000-500);
%     temp.vol(temp.vol<0)=0;
%     temp.vol(temp.vol>100)=100;
%     MRIwrite(temp,[AnatFile{1}(1:end-4) '_corr.nii']);
%     AnatFile = cellstr(ls('2*_corr.nii'));
end
if isempty(AnatFile{1})
    AnatFile = cellstr(ls('su*.nii'));
end
if isempty(AnatFile{1})
    AnatFile = cellstr(ls('s*.nii'));
end

fno = AnatFile;
temp = strcat(varargin{1},'\',AnatFile{1},',1');
% AnatFile = cell(1,1);
AnatFile{1} = temp;
% AnatFile = cell(1,2);
% AnatFile{1} = T1FileDir;
% MeanFile = cellstr(ls('mean*nii'));
% MeanFile{1} = strcat(EPIFileDir,'/',MeanFile{1});
%%
cd(varargin{1})
Seg1 = cellstr(ls('mwc1*nii'));
Seg2 = cellstr(ls('y_s*nii'));
if ~isempty(Seg1{1}) & ~isempty(Seg2{1})
    Seg1{1} = strcat(varargin{1},'/',Seg1{1},',1');
    Seg2{1} = strcat(varargin{1},'/',Seg2{1});
end
cd(CurrentDir)
%%


clear matlabbatch
%%%%%%%%%%%%%%%%%
%%%    preprocess_job
%Dicom import
%%
% matlabbatch{1}.spm.util.import.dicom.data = AnatFile{1}
% %%
% matlabbatch{1}.spm.util.import.dicom.root = 'flat';
% matlabbatch{1}.spm.util.import.dicom.outdir = {varargin{1}};
% matlabbatch{1}.spm.util.import.dicom.protfilter = '.*';
% matlabbatch{1}.spm.util.import.dicom.convopts.format = 'nii';
% matlabbatch{1}.spm.util.import.dicom.convopts.icedims = 0;
%Seg
% if isempty(Seg1{1}) | isempty(Seg2{1})
%     matlabbatch{1}.spm.spatial.preproc.channel.vols(1) = cfg_dep('DICOM Import: Converted Images', substruct('.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','files'));
    matlabbatch{1}.spm.spatial.preproc.channel.vols{1} = AnatFile{1};
    switch types
        case 0
            matlabbatch{end}.spm.spatial.preproc.channel.biasreg = 0.001;
        case 1
            matlabbatch{end}.spm.spatial.preproc.channel.biasreg = 0.0001;
    end
    matlabbatch{end}.spm.spatial.preproc.channel.biasfwhm = 20;
    matlabbatch{end}.spm.spatial.preproc.channel.write = [0 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(1).tpm = {[atlas_path '\TPM.nii,1']};
    matlabbatch{end}.spm.spatial.preproc.tissue(1).ngaus = 1;
    matlabbatch{end}.spm.spatial.preproc.tissue(1).native = [1 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(1).warped = [1 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(2).tpm = {[atlas_path '\TPM.nii,2']};
    matlabbatch{end}.spm.spatial.preproc.tissue(2).ngaus = 1;
    matlabbatch{end}.spm.spatial.preproc.tissue(2).native = [1 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(2).warped = [1 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(3).tpm = {[atlas_path '\TPM.nii,3']};
    matlabbatch{end}.spm.spatial.preproc.tissue(3).ngaus = 2;
    matlabbatch{end}.spm.spatial.preproc.tissue(3).native = [1 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(3).warped = [1 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(4).tpm = {[atlas_path '\TPM.nii,4']};
    matlabbatch{end}.spm.spatial.preproc.tissue(4).ngaus = 3;
    matlabbatch{end}.spm.spatial.preproc.tissue(4).native = [1 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(4).warped = [1 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(5).tpm = {[atlas_path '\TPM.nii,5']};
    matlabbatch{end}.spm.spatial.preproc.tissue(5).ngaus = 4;
    matlabbatch{end}.spm.spatial.preproc.tissue(5).native = [1 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(5).warped = [1 1];
    matlabbatch{end}.spm.spatial.preproc.tissue(6).tpm = {[atlas_path '\TPM.nii,6']};
    matlabbatch{end}.spm.spatial.preproc.tissue(6).ngaus = 2;
    matlabbatch{end}.spm.spatial.preproc.tissue(6).native = [0 0];
    matlabbatch{end}.spm.spatial.preproc.tissue(6).warped = [0 0];
    matlabbatch{end}.spm.spatial.preproc.warp.mrf = 1;
    matlabbatch{end}.spm.spatial.preproc.warp.cleanup = 1;
    switch types
        case 0
            matlabbatch{end}.spm.spatial.preproc.warp.reg = [0 0.001 0.5 0.05 0.2];
        case 1
            matlabbatch{end}.spm.spatial.preproc.warp.reg = [0 0.0001 0.2 0.01 0.1];
    end
    matlabbatch{end}.spm.spatial.preproc.warp.affreg = 'subj';
    matlabbatch{end}.spm.spatial.preproc.warp.fwhm = 0;
    matlabbatch{end}.spm.spatial.preproc.warp.samp = 1.5;
    matlabbatch{end}.spm.spatial.preproc.warp.write = [1 1];

%     %Nor
%     matlabbatch{end+1}.spm.spatial.normalise.write.subj.def(1) = cfg_dep('Segment: Forward Deformations', substruct('.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','fordef', '()',{':'}));
%     matlabbatch{end}.spm.spatial.normalise.write.subj.resample(1) = cfg_dep('Segment: Bias Corrected (1)', substruct('.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','channel', '()',{1}, '.','biascorr', '()',{':'}));    
%     % matlabbatch{end}.spm.spatial.normalise.write.subj.resample = FunctionalFile;
%     matlabbatch{end}.spm.spatial.normalise.write.woptions.bb = [-48.5313  -84.5313  -39.0078
%                                                               51.9688   51.9687   68.9922];
%     matlabbatch{end}.spm.spatial.normalise.write.woptions.vox = [0.5 0.5 0.5];
%     matlabbatch{end}.spm.spatial.normalise.write.woptions.interp = 4;
%     matlabbatch{end}.spm.spatial.normalise.write.woptions.prefix = 'w';

% ftest = cellstr(ls('*.nii'));
% if ~isempty(ftest{1})
    %Cor
%     matlabbatch{end+1}.spm.spatial.coreg.estimate.source(1) = cfg_dep('Segment: mwc1 Images', substruct('.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','tiss', '()',{1}, '.','mwc', '()',{':'}));
%     
% else
%     matlabbatch{1}.spm.spatial.coreg.estimate.source = Seg1;
% end
%     
%     
% 
% matlabbatch{end}.spm.spatial.coreg.estimate.ref = MeanFile;
% matlabbatch{end}.spm.spatial.coreg.estimate.other = {''};
% matlabbatch{end}.spm.spatial.coreg.estimate.eoptions.cost_fun = 'nmi';
% matlabbatch{end}.spm.spatial.coreg.estimate.eoptions.sep = [4 2];
% matlabbatch{end}.spm.spatial.coreg.estimate.eoptions.tol = [0.02 0.02 0.02 0.001 0.001 0.001 0.01 0.01 0.01 0.001 0.001 0.001];
% matlabbatch{end}.spm.spatial.coreg.estimate.eoptions.fwhm = [7 7];
%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% 
% if isempty(Seg1{1}) | isempty(Seg2{1})
%     %Nor
%     matlabbatch{end+1}.spm.spatial.normalise.write.subj.def(1) = cfg_dep('Segment: Forward Deformations', substruct('.','val', '{}',{2}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','fordef', '()',{':'}));
% else
%     matlabbatch{end+1}.spm.spatial.normalise.write.subj.def = Seg2;
% end
% matlabbatch{end}.spm.spatial.normalise.write.subj.resample(1) = cfg_dep('Segment: Bias Corrected (1)', substruct('.','val', '{}',{2}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','channel', '()',{1}, '.','biascorr', '()',{':'}));    
% % matlabbatch{end}.spm.spatial.normalise.write.subj.resample = FunctionalFile;
% matlabbatch{end}.spm.spatial.normalise.write.woptions.bb = [-48.5313  -84.5313  -39.0078
%                                                           51.9688   51.9687   68.9922];
% matlabbatch{end}.spm.spatial.normalise.write.woptions.vox = [0.5 0.5 0.5];
% matlabbatch{end}.spm.spatial.normalise.write.woptions.interp = 4;
% matlabbatch{end}.spm.spatial.normalise.write.woptions.prefix = 'w';
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%
% %Smooth
% % matlabbatch{end+1}.spm.spatial.smooth.data(1) = cfg_dep('Normalise: Write: Normalised Images (Subj 1)', substruct('.','val', '{}',{3}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('()',{1}, '.','files'));
% NorData = cellstr(ls('w4*nii'));
% NorData{1} = strcat(EPIFileDir,'/',NorData{1});
% matlabbatch{end+1}.spm.spatial.smooth.data = NorData;
% matlabbatch{end}.spm.spatial.smooth.fwhm = [8 8 8];
% matlabbatch{end}.spm.spatial.smooth.dtype = 64;
% matlabbatch{end}.spm.spatial.smooth.im = 0;
% matlabbatch{end}.spm.spatial.smooth.prefix = 's';
% end


%%%%%%%%%%
c = clock;

matfile = sprintf('%spreprocess_%d.mat', batchdir, c(1)*100000000 + c(2)*1000000 ...
                            + c(3)*10000 + c(4)*100 + c(5));
% save(matfile,'matlabbatch');
jobs = matfile;
spm_jobman('run',matlabbatch);
% spm_jobman('interactive',matlabbatch);
% cd(SMSFileDir)
% end

fnm = cellstr(ls(['c*' fno{1}]));
for ii = 1:3
    ma = MRIread(fnm{ii});
    if ii == 1
        mask = ma.vol;
    else
        mask = mask + ma.vol;
    end
end
fn = cellstr(ls(['m' fno{1}]));
T1 = MRIread(fn{1});
MRIwrite(T1,'mT1.nii');
T1.vol = T1.vol.*mask;
MRIwrite(T1,'mT1_BET.nii');
% delTarget = {'a*'};
%          
% for d = 1:length(delTarget)
%     DelFile = cellstr(ls(delTarget{d}));
%     if(length(DelFile)==1)
%        continue
%     else
%        for df = 1:length(DelFile)
%            delete(DelFile{df})
%        end
%    end
% end
% 
%    dat = cellstr(ls('rp*txt'));   
%     A=importdata(dat{1});
%     if max(max(A))>=3 || min(min(A))<=-3
%         fprintf('Subj movement exceed the limit!!! Plz Check!!!!\n')
%         fprintf('Subj movement exceed the limit!!! Plz Check!!!!\n')
%         fprintf('Subj movement exceed the limit!!! Plz Check!!!!\n')
%     end

cd(CurrentDir)


end

