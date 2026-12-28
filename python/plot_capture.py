import matplotlib.pyplot as plt

samples = []                # empty list to hold numbers

with open("capture.txt") as file:   # open file for reading
    for line in file:
        samples.append(int(line))

print("read", len(samples), "samples")
print("first 5:", samples[:5])

wires = []          # one list per wire

for w in range(8):
    bits = []
    for s in samples:
        bits.append((s >> w) & 1)
    wires.append(bits)

print("wire 0, first 10:", wires[0][:10])

SHOW = 128      # number of samples to draw

# make 8 graphs stacked on each other
fig, axes = plt.subplots(8, 1, sharex=True, figsize=(10, 6))

for w in range(8):
    axes[w].step(range(SHOW), wires[w][:SHOW], where="post")
    axes[w].axvline(0, color="red") # trigger
    axes[w].set_ylabel("wire " + str(w), rotation=0, ha="right")
    axes[w].set_yticks([])

axes[0].set_title("Logic Analyzer Capture")
axes[7].set_xlabel("sample number")

plt.savefig("screenshots/capture_plot.png", bbox_inches="tight") # saving picture
plt.show()