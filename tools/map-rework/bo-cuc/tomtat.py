"""Dựng dữ liệu cả map một lần và cất vào tệp tạm để các bước vẽ, kiểm, dựng thử dùng chung. python3 tomtat.py RA.pkl"""
import pickle
import sys

import nen

if __name__ == "__main__":
    pickle.dump(nen.tong(), open(sys.argv[1], "wb"))
