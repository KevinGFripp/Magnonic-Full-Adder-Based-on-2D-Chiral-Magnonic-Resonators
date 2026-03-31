# Linear Output Layer Optimisation for Magnonic Full Adder

<img width="1026" height="620" alt="Figure" src="https://github.com/user-attachments/assets/9d475871-98fe-4164-ba80-92cc91931690" />



## Overview

This repository contains the code and reduced-size data to compute the optimal configuration of N points per output, corresponding to the results of Fig. 2.

> K. G. Fripp, Y. Wang, O. Kyriienko, A. V. Shytov, and V. V. Kruglyak, "Magnonic Full Adder Based on 2D Chiral Magnonic Resonators", arXiv:2603.00258 (2026). \\\[\\\[arXiv]](https://arxiv.org/abs/2603.00258)

## Project Structure

```
magnonic-full-adder-rc/
├── Parallel\\\_Search\\\_Method/   # Method and results for parallel search method for N = 1:5 points.
├── Iterative\\\_Thresholded\\\_Least\\\_Squares\\\_Method/ # Method and results for ITLS method for N = 6:8 points.
├── Error\\\_Versus\\\_Points/ # Script and optimal residual errors to plot logarithmic dependence of the error, for points N = 1:8 
├── Noise\\\_Training/ # Script and data for training method and results of the linear weighting for different noise levels, r\\\_noise = 0:5.
├── requirements.txt # Required MATLAB toolboxes
└── README.md
```

## Results

All relevant results are stored in each folder's "Results" folder, in .mat format.



### Parallel Search Method

In the methods folder, the optimised data may be obtained by running the script "Solve\_For\_Number\_of\_Positions.m". This will generate the residuals, index positions and weights per logical output for each "N" points 1:5.



### ITLS Method

In the methods folder, the optimised data may be obtained by running the script "Solve\_For\_Number\_of\_Positions.m".



### Noise Training

The results may be obtained by running the script "ArtificialNoisePerturbationTraining.m".



### Error versus Points

The error results obtained for N points between 1:8 may be plotted from the script "PlotErrorVersusPoints.m", in the Results folder.



## Citation

If you use this code in your research, please cite:

```bibtex
@article{fripp2026magnonic,
  title={Magnonic Full Adder Based on 2D Chiral Magnonic Resonators},
  author={Fripp, KG and Wang, Y and Kyriienko, O and Shytov, AV and Kruglyak, VV},
  journal={arXiv preprint arXiv:2603.00258},
  year={2026}
}
```

