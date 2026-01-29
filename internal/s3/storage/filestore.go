package storage

import (
	"io"
	"os"
	"path/filepath"
)

type FileStorage struct {
	BaseDir string
}

func NewFileStorage(baseDir string) (*FileStorage, error) {
	if err := os.MkdirAll(baseDir, 0755); err != nil {
		return nil, err
	}
	return &FileStorage{BaseDir: baseDir}, nil
}

func (s *FileStorage) PutObject(bucket string, key string, data io.Reader) error {
	path := filepath.Join(s.BaseDir, bucket, key)
	if err := os.MkdirAll(filepath.Dir(path), 0755); err != nil {
		return err
	}

	f, err := os.Create(path)
	if err != nil {
		return err
	}
	defer f.Close()

	_, err = io.Copy(f, data)
	return err
}

func (s *FileStorage) GetObject(bucket string, key string) (io.ReadCloser, error) {
	path := filepath.Join(s.BaseDir, bucket, key)
	return os.Open(path)
}

func (s *FileStorage) DeleteObject(bucket string, key string) error {
	path := filepath.Join(s.BaseDir, bucket, key)
	return os.Remove(path)
}
