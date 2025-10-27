# Import required libraries
import kaggle
import zipfile
import os
import pandas as pd

class DownloadsFile:
    def __init__(self):
        # Initialize Kaggle API and authenticate
        self.api = kaggle.KaggleApi()
        self.api.authenticate()

    def create_directory(self, file):
        # Create directory if it doesn't exist and navigate to it
        try:
            if not (os.path.isdir(file) and os.path.exists(file)):
                os.makedirs(file)
            os.chdir(file)
        except Exception as e:
            print(f"Error creating or accessing directory: {e}")

    def download_data(self, url):
        # Download dataset from Kaggle and unzip it
        try:
            self.api.dataset_download_files(
                url,
                path="./",
                unzip=False
            )
            zip_file_path = os.path.join("./", f"{url.split('/')[-1]}.zip")
            if os.path.exists(zip_file_path):
                with zipfile.ZipFile(zip_file_path, 'r') as zip_ref:
                    print("Extracting files...")
                    zip_ref.extractall("./")
                os.remove(zip_file_path)
            else:
                print(f"ZIP file not found: {zip_file_path}")
        except Exception as e:
            print(f"Error downloading from Kaggle: {e}")

    def combined_data(self, path1, path2, path3):
        # Combine train and test CSV files into a single file
        try:
            train = pd.read_csv(path1)
            test = pd.read_csv(path2)
            fraud_combined = pd.concat([train, test])
            fraud_combined.to_csv(path3, index=False)
            print(f"Combined data saved to {path3}")
        except Exception as e:
            print(f"Error combining data: {e}")

if __name__ == '__main__':
    downloader = DownloadsFile()
    downloader.create_directory("/app/data")
    downloader.download_data("kartik2112/fraud-detection")
    downloader.combined_data("/app/data/fraudTrain.csv", "/app/data/fraudTest.csv", "/app/data/fraud_combined.csv")