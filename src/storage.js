const fs = require('node:fs/promises');
const path = require('node:path');
const { Storage } = require('@google-cloud/storage');

function createStorage({ reportsDir, reportsBucket }) {
  if (reportsBucket) {
    const bucket = new Storage().bucket(reportsBucket);

    return {
      async save(name, content) {
        await bucket.file(name).save(content, { contentType: 'application/json' });
        return `gs://${reportsBucket}/${name}`;
      },
    };
  }

  return {
    async save(name, content) {
      const filePath = path.join(reportsDir, name);
      await fs.mkdir(reportsDir, { recursive: true });
      await fs.writeFile(filePath, content);
      return filePath;
    },
  };
}

module.exports = { createStorage };
