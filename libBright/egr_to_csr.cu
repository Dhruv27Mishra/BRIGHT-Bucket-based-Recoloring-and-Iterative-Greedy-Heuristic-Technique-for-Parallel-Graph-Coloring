#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void read_egr_binary(const char *filename, int **row_ptr, int **col_idx, int *num_vertices, int *num_edges) {
    FILE *file = fopen(filename, "rb");
    if (!file) { perror("Error opening EGR file"); exit(EXIT_FAILURE); }
    fread(num_vertices, sizeof(int), 1, file);
    fread(num_edges, sizeof(int), 1, file);
    *row_ptr = (int *)malloc((*num_vertices + 1) * sizeof(int));
    *col_idx = (int *)malloc((*num_edges) * sizeof(int));
    fread(*row_ptr, sizeof(int), *num_vertices + 1, file);
    fread(*col_idx, sizeof(int), *num_edges, file);
    fclose(file);
}

void write_csr(const char *filename, int *row_ptr, int *col_idx, int num_vertices, int num_edges) {
    FILE *file = fopen(filename, "w");
    if (!file) { perror("Error opening output CSR file"); exit(EXIT_FAILURE); }
    fprintf(file, "%d %d\n", num_vertices, num_edges);
    for (int i = 0; i <= num_vertices; i++) {
        fprintf(file, "%d\n", row_ptr[i]);
    }
    for (int i = 0; i < num_edges; i++) {
        fprintf(file, "%d\n", col_idx[i]);
    }
    fclose(file);
}

int main(int argc, char *argv[]) {
    if (argc != 3) {
        printf("Usage: %s <input_file.egr> <output_file.csr>\n", argv[0]);
        return 1;
    }
    const char *input_file = argv[1];
    const char *output_file = argv[2];
    int *row_ptr, *col_idx, num_vertices, num_edges;
    read_egr_binary(input_file, &row_ptr, &col_idx, &num_vertices, &num_edges);
    write_csr(output_file, row_ptr, col_idx, num_vertices, num_edges);
    free(row_ptr);
    free(col_idx);
    printf("Conversion complete. CSR file written to %s\n", output_file);
    return 0;
} 